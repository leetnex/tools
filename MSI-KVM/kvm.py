import logging
import time
import sys
from pathlib import Path
from ddc import c, w, user, dx, monitors, read

ROOT = Path(__file__).resolve().parent
DP = 15
TYPE_C = 19  # MAG401QR VCP 0x60 readback while USB was on the Mac.

def retry(fn):
    for attempt in range(10):
        try:
            return fn()
        except OSError:
            if attempt == 9:
                raise
            time.sleep(.2)

def model(handle):
    length = w.DWORD()
    if not dx.GetCapabilitiesStringLength(handle, c.byref(length)):
        raise c.WinError(c.get_last_error())
    buf = c.create_string_buffer(length.value)
    if not dx.CapabilitiesRequestAndCapabilitiesReply(handle, buf, length):
        raise c.WinError(c.get_last_error())
    return b'model(MAG401QR)' in buf.value

def switch(test=False):
    handles = monitors()
    try:
        targets = []
        for h in handles:
            try:
                if retry(lambda: model(h)):
                    targets.append(h)
            except OSError:
                continue
        if len(targets) != 1:
            raise RuntimeError(f'MAG401QR count {len(targets)}')
        h = targets[0]
        current = retry(lambda: read(h))
        logging.info('MAG401QR input=%d test=%s', current, test)
        if current == DP and not test:
            if not dx.SetVCPFeature(h, 0x60, TYPE_C):
                raise c.WinError(c.get_last_error())
            logging.info('Requested input %d', TYPE_C)
            time.sleep(2)
            try:
                actual = retry(lambda: read(h))
            except OSError:
                logging.warning('No DDC readback after switch')
            else:
                logging.info('Readback input=%d expected=%d', actual, TYPE_C)
    finally:
        for h in handles:
            dx.DestroyPhysicalMonitor(h)

def main():
    if '--test' in sys.argv:
        switch(True)
        return
    if not user.RegisterHotKey(None, 1, 0x4006, 0x7B):
        raise RuntimeError('Ctrl+Shift+F12 unavailable')
    logging.info('Registered Ctrl+Shift+F12')
    msg = w.MSG()
    ready = 0
    try:
        while user.GetMessageW(c.byref(msg), None, 0, 0) > 0:
            if msg.message == 0x312 and msg.wParam == 1 and time.monotonic() > ready:
                try:
                    switch()
                except Exception:
                    logging.exception('Switch failed')
                ready = time.monotonic() + 3
    finally:
        user.UnregisterHotKey(None, 1)

if __name__ == '__main__':
    logging.basicConfig(filename=ROOT/'kvm.log', level=logging.INFO,
                        format='%(asctime)s %(message)s')
    try:
        main()
    except Exception:
        logging.exception('Startup failed')
        raise
