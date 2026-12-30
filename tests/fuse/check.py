"""Run programs in the real Fuse emulator and check every screen automatically.

    .venv/bin/python tests/fuse/check.py OUT_DIR [name ...]     # no names: everything
    .venv/bin/python tests/fuse/check.py OUT_DIR --self-test    # wrong expectations must be caught
    .venv/bin/python tests/fuse/check.py OUT_DIR --skip-unchanged

Each program is built once with pasmo --tapbas.  That one tape is run in the emulator in tests/test_lib.py,
which says what the screen should be, and in Fuse.  All 256x192 pixels, their colours and the border must
agree, in two screenshots running.  OUT_DIR gets the tapes, the screenshots and timing.tsv.

With --skip-unchanged a program is not run in Fuse when it passed before with the same tape, the same expected
screens, this same file and the same Fuse.  Without it everything runs."""
import functools, hashlib, json, os, shutil, struct, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
FUSE = os.environ.get('FUSE', '/Applications/Fuse.app/Contents/MacOS/Fuse')
# Fuse starts with the settings the user last saved. Set everything that changes the picture or the timing,
# and do not let these runs save anything back.
OPTIONS = ['--graphics-filter', 'normal', '--no-bw-tv', '--no-full-screen', '--rate', '1', '--speed=100',
           '--no-autosave-settings']
PROBE = 'g00_probe128'                              # lives in tests/, not lib/
BLACK = (0, 0, 0)
LAUNCHES = 8
SPEED = 1000                                        # per cent, for pictures that come to rest
PASSED = os.path.join(HERE, '.passed.json')         # name -> fingerprint of what last passed
NOMINAL = (0, 200, 255)                             # what off, normal and bright look like in a screenshot


def level(raw):
    return tuple(0 if v < 100 else 2 if v > 230 else 1 for v in raw)


def load_test_lib():
    sys.path.insert(0, os.path.join(ROOT, 'tests'))
    import test_lib                                 # imported, it runs none of its tests
    return test_lib


# ---- colours ------------------------------------------------------------------
def rgb(number, bright):
    """A Spectrum colour as (red, green, blue) levels: 0 off, 1 normal, 2 bright."""
    level = 2 if bright else 1
    return (level if number & 2 else 0, level if number & 4 else 0, level if number & 1 else 0)


def screen_memory(machine):
    if hasattr(machine, 'bank'): return bytes(machine.bank(machine.screen_bank)[:6912])
    return bytes(machine.rd(0x4000 + i) for i in range(6912))


@functools.lru_cache(maxsize=None)
def expected_row(bits, attrs, flash_on):
    """256 pixels from 32 bytes and their colours. Rows are cached: most rows of most screens are the same."""
    line = []
    for byte, attr in zip(bits, attrs):
        ink, paper = rgb(attr & 7, attr & 64), rgb(attr >> 3 & 7, attr & 64)
        if attr & 128 and flash_on: ink, paper = paper, ink
        line += [(ink, paper) if byte & (0x80 >> x) else (paper, ink) for x in range(8)]
    return line


def expected_screen(memory, flash_on):
    """192 rows of 256 pixels, each as (its colour, the other colour of its square). Do not alter a row."""
    rows = []
    for y in range(192):
        start = ((y & 0xC0) << 5) + ((y & 7) << 8) + ((y & 0x38) << 2)
        attrs = 6144 + (y // 8) * 32
        rows.append(expected_row(memory[start:start + 32], memory[attrs:attrs + 32], flash_on))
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


def red_blue_black(lines):
    """g27_budget: red while the ships are erased, blue while they are drawn, then black."""
    order = [rgb(2, False), rgb(1, False), BLACK]
    pure = [next(iter(c)) for c in lines if len(c) == 1]
    runs = [c for i, c in enumerate(pure) if i == 0 or c != pure[i - 1]]
    if runs and runs[0] == BLACK: runs = runs[1:]          # the top lines, before the loop starts
    if runs != order: return f'border should go red, blue, black, saw {runs}'
    for colour, low, high in ((order[0], 5, 40), (order[1], 130, 200)):
        if not low <= pure.count(colour) <= high: return f'{colour} band is {pure.count(colour)} lines'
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
                   'g25_zxe_sprite': 500, 'g26_anim_two': 10, 'g26_anim_delay': 500, 'g26_anim_bank': 20,
                   'g27_flip': 120, 'g27_main_loop': 240, 'g27_budget': 240,
                   'g28_star_one': 200, 'g28_star_table': 200, 'g28_random': 200, 'g28_parallax': 200, 'comet_02': 200,
                   'g29_enemy_one': 200, 'g29_enemy_table': 200, 'g29_enemy_zigzag': 200, 'g29_enemy_home': 200,
                   'g30_bullets_enemies': 200, 'g30_explode': 200,
                   'g31_sfx_laser': 128, 'g31_sfx_boom': 128,
                   'g32_tune_frame': 128, 'g32_zxe_play': 128, 'g32_music_sfx': 128, 'g32_drums': 128}
STOP_AFTER = {'comet_03': 150, 'comet_04': 150, 'g34_wave_timer': 400, 'g34_wave_script': 400,
              'g34_formation': 150, 'g34_harder': 400, 'g34_tuning': 400}                    # never repeats: a copy that freezes after this many loops
VARIANTS = {'comet_05_playing': ('comet_05', '    CALL title_screen\n')}   # the same program less one line
STOP_AFTER['comet_05_playing'] = 300
MAY_VANISH = {'g24_erase'}                          # it flickers: a shot may show it rubbed out
SLOW = {'g23_fill_slow': 6400, 'g33_lives': 2400}                      # frames before the picture stops changing

MOVING_BORDERS = {'g17_border_cycle': stripes, 'g17_border_slow': any_one_colour, 'g20_plot_slow': red_over_black,
                  'g24_compare': red_green_black, 'g27_budget': red_blue_black}


def stopping_copy(source, loops, path):
    """The program, stopping for good after `loops` turns of its main loop. What is on the screen then
    depends only on the number of turns, so it can be compared exactly."""
    text = open(source).read()
    assert text.count('    CALL flip\n    JR main\n') == 1, source
    open(path, 'w').write(text.replace('    CALL flip\n    JR main\n', f'''    CALL flip
    LD HL, (tm_loops)
    INC HL
    LD (tm_loops), HL
    LD DE, {loops}
    OR A
    SBC HL, DE
    JP NZ, main
tm_stop:
    JR tm_stop
tm_loops: DEFW 0
'''))
    return path


class Case:
    def __init__(self, T, name, out):
        self.name, folder = name, os.path.join(ROOT, 'tests') if name == PROBE else T.LIB
        self.tap = f'{out}/taps/{name}.tap'
        source = f'{folder}/{name}.asm'
        if name in VARIANTS:
            base, line = VARIANTS[name]
            text = open(f'{T.LIB}/{base}.asm').read()
            assert text.count(line) == 1, (name, line)
            source = f'{out}/taps/{name}_source.asm'
            open(source, 'w').write(text.replace(line, ''))
        if name in STOP_AFTER:
            source = stopping_copy(source, STOP_AFTER[name], f'{out}/taps/{name}.asm')
        subprocess.run(['pasmo', '-I', T.LIB, '--tapbas', source, self.tap], check=True, capture_output=True, cwd=T.LIB)
        self.machine = '128' if T.machine_for(name) is T.Spectrum128 else '48'
        self.frames = SLOW.get(name)
        emulated = T.load_program(name, frames=self.frames or 600, tap=self.tap)
        memory = screen_memory(emulated)
        self.memories = [memory]                    # what the screens below were made from
        self.screens = [expected_screen(memory, False), expected_screen(memory, True)]   # FLASH: either phase
        if not emulated.border:                     # the program left it alone: ask BASIC's BORDCR
            emulated.border = [emulated.rd(0x5C48) >> 3 & 7]
        self.emulated_border = emulated.border[-1:]
        self.border = MOVING_BORDERS.get(name) or solid(rgb(emulated.border[-1], False))
        self.moving = name in MOVING_BORDERS or name in MOVING_PICTURES
        if name in MOVING_PICTURES:
            seen = {}
            for _ in range(MOVING_PICTURES[name]):
                emulated.run_frames(1)
                memory = screen_memory(emulated)
                if memory not in seen: seen[memory] = expected_screen(memory, False)
            self.memories = list(seen)
            self.screens = list(seen.values())
            if name in MAY_VANISH:                  # nothing but black paper
                self.screens.append([[(BLACK, rgb(7, True))] * 256 for _ in range(192)])

    def fingerprint(self):
        """Changes if anything that decides this case does: the tape, what is expected, the rules in this file
        or the emulator."""
        fuse, whole = os.stat(FUSE), hashlib.sha256()
        for part in (open(self.tap, 'rb').read(), open(__file__, 'rb').read(), b''.join(self.memories),
                     repr((self.machine, self.emulated_border, fuse.st_size, fuse.st_mtime)).encode()):
            whole.update(hashlib.sha256(part).digest())
        return whole.hexdigest()

    def difference(self, shot):
        got = shot.screen()
        screens = self.screens
        if len(screens) > 2:                        # many candidates: compare in full only with the nearest
            seen = [[level(raw) for raw in row] for row in got]
            known = {}                              # (line, which row) -> pixels that differ
            def distance(want):
                total = 0
                for y, row in enumerate(want):
                    key = (y, id(row))
                    if key not in known: known[key] = sum(a != b[0] for a, b in zip(seen[y], row))
                    total += known[key]
                return total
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
    def wait(seconds):                              # gives up as soon as Fuse has gone
        end = time.time() + seconds
        while time.time() < end and fuse.poll() is None: time.sleep(0.1)

    for launch in range(1, LAUNCHES + 1):           # Fuse 1.5.6 sometimes crashes at start-up
        speed = [] if case.moving else [f'--speed={SPEED}']
        fuse = subprocess.Popen([FUSE, *OPTIONS, '--machine', case.machine, '--no-sound', *speed, '--tape', case.tap],
                                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            started, matches, reason, borders = time.time(), 0, 'no screenshot', set()
            pictures = set()
            wait(1.5)
            while time.time() - started < timeout and fuse.poll() is None:
                wait(0.8)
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
    args = [a for a in sys.argv[1:] if a not in ('--self-test', '--skip-unchanged')]
    testing_itself = '--self-test' in sys.argv
    skipping = '--skip-unchanged' in sys.argv and not testing_itself
    if not args: sys.exit(__doc__)
    out, names = os.path.abspath(args[0]), [os.path.basename(n).removesuffix('.asm') for n in args[1:]]
    everything = not names and not testing_itself
    T = load_test_lib()
    names = names or (['first', 'colour', 'g18_colour_bits', 'g19_zxe_udg', 'g20_plot_one'] if testing_itself else [*T.PROGRAMS, *VARIANTS, PROBE])
    for sub in ('taps', 'shots'): os.makedirs(f'{out}/{sub}', exist_ok=True)
    winid = f'{out}/winid'
    subprocess.run(['swiftc', '-O', f'{HERE}/winid.swift', '-o', winid], check=True)
    subprocess.Popen(['caffeinate', '-d', '-i', '-w', str(os.getpid())])   # a sleeping Mac gives no screenshots
    passed = json.load(open(PASSED)) if os.path.exists(PASSED) else {}
    failed, relaunched, skipped, times = [], [], [], {}
    began = time.time()

    def one(case):
        start = time.time()
        try:
            reason, launches = run_case(case, out, winid)
            if not reason and testing_itself:
                missed = self_test(case)
                reason = f'self-test missed: {", ".join(missed)}' if missed else ''
        except Exception as e:
            reason, launches = f'{type(e).__name__}: {e}', 0
        times[case.name] += [time.time() - start, launches]
        if reason: failed.append(case.name)
        if launches > 1: relaunched.append(case.name)
        if reason: passed.pop(case.name, None)
        else: passed[case.name] = case.mark
        print(f'{"FAIL" if reason else "PASS"} {case.name}' + (f'  -> {reason}' if reason else ''), flush=True)

    with ThreadPoolExecutor(3) as pool:
        running = []
        for name in names:                          # prepared one at a time (the emulator is not shared between
            start = time.time()                     # threads), while Fuse runs the ones already prepared
            case = Case(T, name, out)
            case.mark = case.fingerprint()
            times[name] = [time.time() - start]
            if skipping and passed.get(name) == case.mark:
                times[name] += [0, 0]
                skipped.append(name)
                print(f'SKIP {name}  (unchanged since it passed)', flush=True)
            else:
                running.append(pool.submit(one, case))
        for job in running: job.result()
    with open(PASSED, 'w') as f: json.dump(passed, f, indent=0, sort_keys=True)
    with open(f'{out}/timing.tsv', 'w') as f:
        f.write('program\tprepare_s\tfuse_s\tlaunches\n')
        for name, (prepare, fuse_time, launches) in times.items():
            f.write(f'{name}\t{prepare:.1f}\t{fuse_time:.1f}\t{launches}\n')
    if everything:                                  # the key press checks of chapter 17
        if subprocess.run([sys.executable, f'{HERE}/key_after_return.py', f'{out}/keys']).returncode:
            failed.append('key_after_return')
        import frame_rate                           # do the game loops keep 50 pictures a second?
        failed += [f'frame_rate:{n}' for n in frame_rate.run(f'{out}/frames')]
    slowest = sorted(times, key=lambda n: -sum(times[n][:2]))[:3]
    print(f'\ntook {time.time() - began:.0f} s; preparing {sum(t[0] for t in times.values()):.0f} s; '
          f'slowest: {", ".join(f"{n} {sum(times[n][:2]):.0f} s" for n in slowest)}')
    ran = len(names) - len(skipped)
    print(f'{ran - len([f for f in failed if f in names])}/{ran} screens matched'
          f'{f"; skipped as unchanged: {len(skipped)}" if skipped else ""}'
          f'{"; failed: " + " ".join(failed) if failed else ""}'
          f'{"; needed more than one launch: " + str(len(relaunched)) if relaunched else ""}')
    sys.exit(1 if failed else 0)


if __name__ == '__main__':
    main()
