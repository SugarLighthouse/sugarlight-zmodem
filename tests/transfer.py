#!/usr/bin/env python3
"""Exercise actual ZMODEM streams over a raw pseudo-terminal, byte-for-byte."""
import argparse
import hashlib
import os
from pathlib import Path
import pty
import select
import errno
import subprocess
import tempfile
import time
import tty
import unittest

parser = argparse.ArgumentParser()
parser.add_argument('--bin-dir', type=Path, required=True)
parser.add_argument('--reference-dir', type=Path)
parser.add_argument('--case', help='Run one unittest case')
args = parser.parse_args()
binaries = args.bin_dir.resolve()
reference = args.reference_dir.resolve() if args.reference_dir else None


def transfer(sender, receiver, files, destination, receive_options=(), hold_final_ack=False):
    tx_master, tx_slave = pty.openpty()
    rx_master, rx_slave = pty.openpty()
    tty.setraw(tx_slave)
    tty.setraw(rx_slave)
    masters = (tx_master, rx_master)
    peers = {tx_master: rx_master, rx_master: tx_master}
    pending = {fd: bytearray() for fd in masters}
    readable = set(masters)
    hold_sender = False
    receiver_tail = b''
    for fd in masters:
        os.set_blocking(fd, False)
    env = dict(os.environ, LC_ALL='C', SHELL='/bin/sh')
    with tempfile.TemporaryFile() as send_log, tempfile.TemporaryFile() as recv_log:
        rx = tx = None
        try:
            rx = subprocess.Popen([str(receiver), '-b', *receive_options], cwd=destination,
                                  stdin=rx_slave, stdout=rx_slave, stderr=recv_log, env=env)
            tx = subprocess.Popen([str(sender), '-b', *map(str, files)],
                                  stdin=tx_slave, stdout=tx_slave, stderr=send_log, env=env)
            os.close(tx_slave)
            os.close(rx_slave)
            tx_slave = rx_slave = None
            # Upstream permits three 10-second farewell retries after files
            # are complete. Leave room for that legitimate closing sequence.
            deadline = time.monotonic() + (5 if hold_final_ack else 60)
            while rx.poll() is None or tx.poll() is None:
                if time.monotonic() > deadline:
                    raise AssertionError('Transfer timed out')
                reads = [fd for fd in readable
                         if not (hold_sender and fd == tx_master and tx.poll() is None)]
                ready, writable, _ = select.select(reads,
                    [fd for fd in masters if pending[fd]], [], 0.05)
                for fd in ready:
                    try:
                        data = os.read(fd, 65536)
                    except BlockingIOError:
                        continue
                    except OSError as error:
                        if error.errno != errno.EIO:
                            raise
                        data = b''
                    if data:
                        if fd == rx_master and hold_final_ack:
                            receiver_tail = (receiver_tail + data)[-128:]
                            if b'\x18B08' in receiver_tail:  # ZHEX ZFIN
                                # Read the sender's farewell only after it exits.
                                # The bytes must survive terminal restoration.
                                hold_sender = True
                        pending[peers[fd]].extend(data)
                    else:
                        readable.discard(fd)
                for fd in writable:
                    try:
                        count = os.write(fd, pending[fd])
                    except BlockingIOError:
                        continue
                    del pending[fd][:count]
            if hold_final_ack and not hold_sender:
                raise AssertionError('ZFIN farewell was not observed')
            if rx.returncode or tx.returncode:
                raise AssertionError(f'transfer exit status: rx={rx.returncode}, tx={tx.returncode}')
        except Exception as error:
            for proc in (tx, rx):
                if proc and proc.poll() is None:
                    proc.kill()
                    proc.wait()
            send_log.seek(0)
            recv_log.seek(0)
            raise AssertionError(f'{error}\nsender: {send_log.read()[-8192:]!r}\nreceiver: {recv_log.read()[-8192:]!r}') from error
        finally:
            for fd in (tx_master, rx_master, tx_slave, rx_slave):
                if fd is not None:
                    os.close(fd)


class TransferTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.base = Path(self.temp.name)
        self.source = self.base / 'source'
        self.target = self.base / 'target'
        self.source.mkdir()
        self.target.mkdir()

    def roundtrip(self, send='slsz', recv='slrz', sender_dir=binaries, receiver_dir=binaries):
        fixtures = {'empty.txt': b'', 'text with spaces.txt': b'Sugarlight\r\nhello\n' * 100,
                    'binary.dat': bytes(range(256)) * 8193, '中文文件.txt': '糖光\n'.encode()}
        for name, data in fixtures.items():
            (self.source / name).write_bytes(data)
        transfer(sender_dir / send, receiver_dir / recv,
                 [self.source / name for name in fixtures], self.target)
        self.assertEqual(set(fixtures), {p.name for p in self.target.iterdir()})
        for name, data in fixtures.items():
            self.assertEqual(hashlib.sha256(data).digest(),
                             hashlib.sha256((self.target / name).read_bytes()).digest(), name)

    def test_brand_commands(self):
        self.roundtrip()

    def test_compatibility_commands(self):
        self.assertEqual((binaries / 'rz').resolve(), binaries / 'slrz')
        self.assertEqual((binaries / 'sz').resolve(), binaries / 'slsz')
        self.roundtrip('sz', 'rz')

    def test_mixed_commands(self):
        self.roundtrip('slsz', 'rz')

    def test_final_ack_survives_sender_exit(self):
        source = self.source / 'farewell.txt'
        source.write_bytes(b'Sugarlight')
        transfer(binaries / 'slsz', binaries / 'slrz', [source], self.target,
                 hold_final_ack=True)
        self.assertEqual((self.target / source.name).read_bytes(), b'Sugarlight')

    def test_existing_file_is_preserved(self):
        (self.source / 'keep.txt').write_bytes(b'new')
        (self.target / 'keep.txt').write_bytes(b'original')
        transfer(binaries / 'slsz', binaries / 'slrz', [self.source / 'keep.txt'], self.target)
        self.assertEqual((self.target / 'keep.txt').read_bytes(), b'original')

    def test_explicit_overwrite(self):
        (self.source / 'keep.txt').write_bytes(b'new')
        (self.target / 'keep.txt').write_bytes(b'original')
        transfer(binaries / 'slsz', binaries / 'slrz', [self.source / 'keep.txt'], self.target, ['-y'])
        self.assertEqual((self.target / 'keep.txt').read_bytes(), b'new')

    @unittest.skipUnless(reference, 'pass --reference-dir for independent upstream interoperability')
    def test_upstream_sender(self):
        self.roundtrip('sz', 'slrz', reference, binaries)

    @unittest.skipUnless(reference, 'pass --reference-dir for independent upstream interoperability')
    def test_upstream_receiver(self):
        self.roundtrip('slsz', 'rz', binaries, reference)


if __name__ == '__main__':
    unittest.main(argv=['transfer.py'] + ([args.case] if args.case else []), verbosity=2)
