"""Run programs in the real Fuse emulator and check every screen automatically.

    .venv/bin/python tests/fuse/check.py OUT_DIR [name ...]     # no names: everything
    .venv/bin/python tests/fuse/check.py OUT_DIR --self-test    # wrong expectations must be caught

Each program is built once with pasmo --tapbas.  That one tape is run in the emulator in tests/test_lib.py,
which says what the screen should be, and in Fuse.  All 256x192 pixels, their colours and the border must
agree, in two screenshots running.  OUT_DIR gets the tapes and the screenshots."""
import os, shutil, struct, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
FUSE = os.environ.get('FUSE', '/Applications/Fuse.app/Contents/MacOS/Fuse')
PROBE = 'g00_probe128'                              # lives in tests/, not lib/
BLACK = (0, 0, 0)
LAUNCHES = 8
NOMINAL = (0, 200, 255)                             # what off, normal and bright look like in a screenshot


def level(raw):
    return tuple(0 if v < 100 else 2 if v > 230 else 1 for v in raw)


def load_test_lib():
    argv, out = sys.argv, sys.stdout
    sys.argv = ['x', 'none']                        # importing it runs its tests: print none of them
    sys.path.insert(0, os.path.join(ROOT, 'tests'))
    import test_lib
    sys.argv, sys.stdout = argv, out
    return test_lib


# ---- colours ------------------------------------------------------------------
def rgb(number, bright):
    """A Spectrum colour as (red, green, blue) levels: 0 off, 1 normal, 2 bright."""
    level = 2 if bright else 1
    return (level if number & 2 else 0, level if number & 4 else 0, level if number & 1 else 0)


def expected_screen(machine, flash_on):
    """192 rows of 256 pixels from the emulator's screen memory, each as (its colour, the other colour of
    its square)."""
    bank = machine.bank(machine.screen_bank) if hasattr(machine, 'bank') else bytes(machine.rd(0x4000 + i) for i in range(6912))
    rows = []
    for y in range(192):
        line = []
        for column in range(32):
            bits = bank[((y & 0xC0) << 5) + ((y & 7) << 8) + ((y & 0x38) << 2) + column]
            attr = bank[6144 + (y // 8) * 32 + column]
            ink, paper = rgb(attr & 7, attr & 64), rgb(attr >> 3 & 7, attr & 64)
            if attr & 128 and flash_on: ink, paper = paper, ink
            line += [(ink, paper) if bits & (0x80 >> x) else (paper, ink) for x in range(8)]
        rows.append(line)
    return rows


# ---- the screenshot -----------------------------------------------------------
class Shot:
    def __init__(self, png):
        bmp = png[:-4] + '.bmp'
        subprocess.run(['sips', '-s', 'format', 'bmp', png, '--out', bmp], check=True, capture_output=True, timeout=20)
        data = open(bmp, 'rb').read()
        os.remove(bmp)
        self.start = struct.unpack_from('<I', data, 10)[0]
        width, height = struct.unpack_from('<ii', data, 18)
        self.step = struct.unpack_from('<H', data, 28)[0] // 8
        self.stride = (width * self.step + 3) // 4 * 4
        self.data, self.height, self.flipped = data, abs(height), height > 0
        self.scale = width / 320                    # Fuse draws 320x240, border included, below its title bar
        self.top = self.height - 240 * self.scale - 0.55

    def at(self, x, y):
        """The colour of point (x, y) of the 320x240 picture."""
        return level(self.raw(x, y))

    def raw(self, x, y):
        column = int((x + 0.5) * self.scale)
        line = int(self.top + (y + 0.5) * self.scale)
        if self.flipped: line = self.height - 1 - line
        o = self.start + line * self.stride + column * self.step
        blue, green, red = self.data[o:o + 3]
        return red, green, blue

    def screen(self):
        return [[self.raw(32 + x, 24 + y) for x in range(256)] for y in range(192)]

    def border(self):
        """The colour of every border line, sampled left and right of the screen (all of it above and below)."""
        lines = []
        for y in range(1, 239):
            xs = (8, 24, 296, 312) if 24 <= y < 216 else (8, 80, 160, 240, 312)
            lines.append({self.at(x, y) for x in xs})
        return lines


# ---- comparing ----------------------------------------------------------------
def screen_difference(want, got):
    """Fuse smooths the picture when its window is not a whole multiple of 320x240, so a pixel one dot wide
    does not reach its full colour.  A square holds only two colours, so each pixel has to be nearer to the
    expected one of the two than to the other.  Then, so that a wrong shade cannot pass, a colour that
    fills at least a 2x2 block of a square has to appear exactly on one of that square's pixels.  Thinner
    strokes never reach their full colour, so a square holding nothing else has no brightness check."""
    def distance(raw, colour): return sum(abs(v - NOMINAL[c]) for v, c in zip(raw, colour))
    wrong, shown, needed = [], set(), {}
    for y in range(192):
        for x in range(256):
            colour, other = want[y][x]
            square = (x // 8, y // 8, colour)
            if x % 8 < 7 and y % 8 < 7 and all(want[y + j][x + i][0] == colour for i, j in ((1, 0), (0, 1), (1, 1))):
                needed.setdefault(square, (x, y))
            if level(got[y][x]) == colour: shown.add(square)
            elif colour == other or distance(got[y][x], colour) >= distance(got[y][x], other): wrong.append((x, y))
    if wrong:
        x, y = wrong[0]
        return f'{len(wrong)} pixels differ, first at x={x} y={y}: want {want[y][x][0]}, got {got[y][x]}'
    for square, (x, y) in needed.items():
        if square not in shown:
            return f'wrong shade in the square at column {square[0]} row {square[1]}: want {square[2]}, got {got[y][x]}'
    return ''


def solid(colour):
    def check(lines):
        seen = set().union(*lines)
        return '' if seen == {colour} else f'border should be all {colour}, saw {sorted(seen)}'
    return check


def red_green_black(lines):
    """g24_compare: a deep red band while the ROM plots, a thin green one for our routine, then black."""
    red, green = rgb(2, False), rgb(4, False)
    first = next((i for i, c in enumerate(lines) if c != {red}), len(lines))
    if not 50 <= first <= 110: return f'red band ends at border line {first}, expected 50 to 110'
    greens = [i for i, c in enumerate(lines) if c == {green}]
    if not 1 <= len(greens) <= 8: return f'expected a thin green band, saw {len(greens)} lines'
    if any(c != {BLACK} for c in lines[max(greens) + 2:]): return 'border below the green band is not all black'
    return ''


def stripes(lines):
    seen = set().union(*lines)
    want = {rgb(n, False) for n in range(8)}
    return '' if seen == want else f'border should show all eight colours, saw {sorted(seen)}'


def any_one_colour(lines):
    seen = set().union(*lines)
    ok = len(seen) == 1 and seen <= {rgb(n, False) for n in range(8)}
    return '' if ok else f'border should be one colour, saw {sorted(seen)}'


def red_over_black(lines):
    """g20_plot_slow: red down to where the drawing finished, about a third of the way, then black."""
    red = rgb(2, False)
    edge = next((i for i, c in enumerate(lines) if c != {red}), len(lines))
    if not 50 <= edge <= 110: return f'red band ends at border line {edge}, expected 50 to 110'
    if any(c != {BLACK} for c in lines[edge + 2:]): return 'border below the red band is not all black'
    return ''


# Pictures that never stop changing: any one the emulator passes through will do, and two different ones must be
# seen. The number is how many frames it takes to pass through all of them.
MOVING_PICTURES = {'g21_move_bounce': 150, 'g24_erase': 400, 'g24_xor': 400, 'g25_preshift_draw': 500,
                   'g25_zxe_sprite': 500, 'g26_anim_two': 10, 'g26_anim_delay': 500, 'g26_anim_bank': 20}
MAY_VANISH = {'g24_erase'}                          # it flickers: a shot may show it rubbed out
SLOW = {'g23_fill_slow': 6400}                      # frames before the picture stops changing

MOVING_BORDERS = {'g17_border_cycle': stripes, 'g17_border_slow': any_one_colour, 'g20_plot_slow': red_over_black,
                  'g24_compare': red_green_black}


class Case:
    def __init__(self, T, name, out):
        self.name, folder = name, os.path.join(ROOT, 'tests') if name == PROBE else T.LIB
        self.tap = f'{out}/taps/{name}.tap'
        subprocess.run(['pasmo', '--tapbas', f'{folder}/{name}.asm', self.tap], check=True, capture_output=True, cwd=T.LIB)
        self.machine = '128' if T.machine_for(name) is T.Spectrum128 else '48'
        self.frames = SLOW.get(name)
        emulated = T.load_program(name, frames=self.frames or 600, tap=self.tap)
        self.screens = [expected_screen(emulated, False), expected_screen(emulated, True)]   # FLASH: either phase
        if not emulated.border:                     # the program left it alone: ask BASIC's BORDCR
            emulated.border = [emulated.rd(0x5C48) >> 3 & 7]
        self.border = MOVING_BORDERS.get(name) or solid(rgb(emulated.border[-1], False))
        self.moving = name in MOVING_BORDERS or name in MOVING_PICTURES
        if name in MOVING_PICTURES:
            seen = {}
            for _ in range(MOVING_PICTURES[name]):
                emulated.run_frames(1)
                memory = bytes(emulated.bank(emulated.screen_bank)[:6912])
                if memory not in seen: seen[memory] = expected_screen(emulated, False)
            self.screens = list(seen.values())
            if name in MAY_VANISH:                  # nothing but black paper
                self.screens.append([[(BLACK, rgb(7, True))] * 256 for _ in range(192)])

    def difference(self, shot):
        got = shot.screen()
        screens = self.screens
        if len(screens) > 2:                        # many candidates: compare in full only with the nearest
            seen = [[level(raw) for raw in row] for row in got]
            def distance(want):
                return sum(a != b[0] for line, row in zip(seen, want) for a, b in zip(line, row))
            screens = sorted(screens, key=distance)[:3]
        differences = [screen_difference(want, got) for want in screens]
        best = '' if '' in differences else differences[0]
        return best or self.border(shot.border())


# ---- running Fuse -------------------------------------------------------------
def run_case(case, out, winid, timeout=45):
    if case.frames: timeout = 90                    # g23_fill_slow runs for two minutes, at five times speed
    """Returns (reason it failed or '', launches needed)."""
    png = f'{out}/shots/{case.name}.png'
    crashes = 0
    for launch in range(1, LAUNCHES + 1):           # Fuse 1.5.6 sometimes crashes at start-up
        speed = [] if case.moving else ['--speed=500']
        fuse = subprocess.Popen([FUSE, '--machine', case.machine, '--no-sound', *speed, '--tape', case.tap],
                                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            started, matches, reason, borders = time.time(), 0, 'no screenshot', set()
            pictures = set()
            time.sleep(3)
            while time.time() - started < timeout and fuse.poll() is None:
                time.sleep(1.3)
                window = subprocess.run([winid, str(fuse.pid)], capture_output=True, text=True, timeout=10).stdout.strip()
                if not window or subprocess.run(['screencapture', '-x', '-o', '-l', window, png],
                                                capture_output=True, timeout=10).returncode:
                    continue
                shot = Shot(png)
                reason = case.difference(shot)
                matches = 0 if reason else matches + 1
                if not reason:
                    borders.add(frozenset().union(*shot.border()))
                    pictures.add(str(shot.screen()) if case.name in MOVING_PICTURES else '')
                # the slow border and the bouncing ship have to be seen to change, too
                if (matches >= 2 and (case.name != 'g17_border_slow' or len(borders) > 1)
                        and (case.name not in MOVING_PICTURES or len(pictures) > 1)):
                    case.shot = shot
                    return '', launch
            if fuse.poll() is None and reason != 'no screenshot':
                return reason or 'matched, but never seen to change', launch
            crashes += fuse.poll() is not None
        finally:
            fuse.kill(); fuse.wait()                # only the Fuse started here
    return f'no screenshot in {LAUNCHES} launches ({crashes} crashed)', LAUNCHES


def self_test(case):
    """Each wrong expectation must be noticed by the comparison itself."""
    good_screens, good_border = case.screens, case.border
    missed = []
    def expect_failure(what):
        if not case.difference(case.shot): missed.append(what)
    def altered(change, rows=range(192), columns=range(256)):
        screens = [[row[:] for row in s] for s in good_screens]
        for s in screens:
            for y in rows:
                for x in columns: s[y][x] = change(*s[y][x])
        return screens
    def wrong_pixel(colour, other):
        return (other, colour) if other != colour else ((1, 1, 1) if colour != (1, 1, 1) else BLACK, colour)
    def shade(colour):
        return (colour[0], colour[1], 2 if colour[2] != 2 else 1)
    for what, (x, y) in (('one pixel', (100, 100)), ('a corner pixel', (255, 191))):
        case.screens = altered(wrong_pixel, [y], [x])
        expect_failure(what)
    case.screens = altered(lambda colour, other: (shade(colour), shade(other)), range(8))
    expect_failure('the colour of the top row')
    case.screens, case.border = good_screens, solid((0, 2, 2))
    expect_failure('the border')
    case.border = good_border
    return missed


def main():
    args = [a for a in sys.argv[1:] if a != '--self-test']
    testing_itself = '--self-test' in sys.argv
    if not args: sys.exit(__doc__)
    out, names = os.path.abspath(args[0]), [os.path.basename(n).removesuffix('.asm') for n in args[1:]]
    everything = not names and not testing_itself
    T = load_test_lib()
    names = names or (['first', 'colour', 'g18_colour_bits', 'g19_zxe_udg', 'g20_plot_one'] if testing_itself else [*T.PROGRAMS, PROBE])
    for sub in ('taps', 'shots'): os.makedirs(f'{out}/{sub}', exist_ok=True)
    winid = f'{out}/winid'
    subprocess.run(['swiftc', '-O', f'{HERE}/winid.swift', '-o', winid], check=True)
    cases = [Case(T, n, out) for n in names]        # one at a time: the emulator is not shared between threads
    failed, relaunched = [], []

    def one(case):
        try:
            reason, launches = run_case(case, out, winid)
            if not reason and testing_itself:
                missed = self_test(case)
                reason = f'self-test missed: {", ".join(missed)}' if missed else ''
        except Exception as e:
            reason, launches = f'{type(e).__name__}: {e}', 0
        if reason: failed.append(case.name)
        if launches > 1: relaunched.append(case.name)
        print(f'{"FAIL" if reason else "PASS"} {case.name}' + (f'  -> {reason}' if reason else ''), flush=True)

    with ThreadPoolExecutor(3) as pool:
        list(pool.map(one, cases))
    if everything:                                  # the key press checks of chapter 17
        if subprocess.run([sys.executable, f'{HERE}/key_after_return.py', f'{out}/keys']).returncode:
            failed.append('key_after_return')
    print(f'\n{len(cases) - len([f for f in failed if f != "key_after_return"])}/{len(cases)} screens matched'
          f'{"; failed: " + " ".join(failed) if failed else ""}'
          f'{"; needed more than one launch: " + str(len(relaunched)) if relaunched else ""}')
    sys.exit(1 if failed else 0)


if __name__ == '__main__':
    main()
