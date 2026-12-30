"""Chapter 17 says what the border does when you press a key after a program has returned on a 128K.
This checks it in Fuse.  Run from the repo root:  .venv/bin/python tests/fuse/key_after_return.py OUT_DIR

macOS does not let a terminal send keys to Fuse without the Accessibility permission, so the key is
"pressed" with Fuse's debugger: once the program has returned, it sets the ROM's LAST_K and the
new-key bit of FLAGS, as the keyboard interrupt would."""
import os, struct, subprocess, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
LIB = os.path.join(HERE, '..', '..', 'lib')
FUSE = os.environ.get('FUSE', '/Applications/Fuse.app/Contents/MacOS/Fuse')
from check import OPTIONS        # the display settings every run uses
BORDER = {'g17_border_return': 'white', 'g17_border_rom': 'green'}   # what the menu should be framed in


def debugger_commands(ret):
    """Press "1" 100 frames after the program's RET at `ret` is reached. 0x7000 is free RAM, used as a counter."""
    mine = f'br {ret:#06x} if [0x8000] == 0x3e && [{ret:#06x}] == 0xc9'
    after = 'br 0x0038 if [0x7000] == 0xa5 && [0x7001]'
    return '\n'.join([mine, 'com 1', 'set 0x7000 0xa5', 'set 0x7001 0', 'continue', 'end',
                      f'{after} < 200', 'com 2', 'set 0x7001 [0x7001] + 1', 'continue', 'end',
                      f'{after} == 100', 'com 3', 'set 0x5c08 49', 'set 0x5c3b [0x5c3b] | 0x20', 'continue', 'end'])


def pixels(png):
    """A function (x, y) -> (red, green, blue) over the screenshot, x and y as fractions of its size."""
    bmp = png[:-4] + '.bmp'
    subprocess.run(['sips', '-s', 'format', 'bmp', png, '--out', bmp], check=True, capture_output=True)
    d = open(bmp, 'rb').read()
    start, width, height, depth = struct.unpack_from('<I', d, 10)[0], *struct.unpack_from('<ii', d, 18), struct.unpack_from('<H', d, 28)[0]
    step, stride = depth // 8, (width * depth + 31) // 32 * 4
    def at(x, y):
        col, row = int(x * width), int(y * abs(height))
        if height > 0: row = height - 1 - row
        b, g, r = d[start + row * stride + col * step:start + row * stride + col * step + 3]
        return r, g, b
    return at


def colour(rgb):
    r, g, b = (v > 128 for v in rgb)
    return {(1, 1, 1): 'white', (0, 1, 0): 'green', (1, 0, 0): 'red', (0, 1, 1): 'cyan'}.get((r, g, b), str(rgb))


def screenshot(name, out, winid):
    src = os.path.join(LIB, f'{name}.asm')
    subprocess.run(['pasmo', '--tapbas', src, f'{out}/{name}.tap'], check=True, capture_output=True, cwd=LIB)
    subprocess.run(['pasmo', src, f'{out}/{name}.bin'], check=True, capture_output=True, cwd=LIB)
    ret = 0x8000 + len(open(f'{out}/{name}.bin', 'rb').read()) - 1
    for attempt in range(8):                       # Fuse sometimes crashes at start-up
        fuse = subprocess.Popen([FUSE, *OPTIONS, '--machine', '128', '--no-sound', '--tape', f'{out}/{name}.tap',
                                 '--debugger-command', debugger_commands(ret)],
                                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            time.sleep(16)
            window = subprocess.run([winid, str(fuse.pid)], capture_output=True, text=True).stdout.strip()
            if fuse.poll() is None and window:
                subprocess.run(['screencapture', '-x', '-o', '-l', window, f'{out}/{name}.png'], check=True)
                return f'{out}/{name}.png'
        finally:
            fuse.kill(); fuse.wait()
    sys.exit(f'{name}: Fuse gave no window in 8 tries')


if __name__ == '__main__':
    out = os.path.abspath(sys.argv[1])
    os.makedirs(out, exist_ok=True)
    winid = f'{out}/winid'
    subprocess.run(['swiftc', '-O', f'{HERE}/winid.swift', '-o', winid], check=True)
    failed = 0
    for name, want in BORDER.items():
        at = pixels(screenshot(name, out, winid))
        border = colour(at(0.01, 0.5))
        row = [colour(at(x / 100, y / 1000)) for x in range(10, 40) for y in range(360, 460, 3)]
        menu = 'cyan' in row                       # the highlighted menu line: proof the key was noticed
        ok = menu and border == want
        failed += not ok
        print(f'{"PASS" if ok else "FAIL"} {name}: menu {"shown" if menu else "not shown"}, border {border} (want {want})')
    sys.exit(1 if failed else 0)
