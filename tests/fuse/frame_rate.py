"""Do the game loops keep 50 pictures a second on a 128K?  Run from the repo root:

    .venv/bin/python tests/fuse/frame_rate.py OUT_DIR [case ...]

Only Fuse can answer: the test emulator does not slow down for memory contention.  Each case is a copy of a
program with a counter added after CALL flip: it counts the loops, out of 500, that took more than one frame,
then turns the border green (none), red (most of them) or yellow (some).  Programs that fly the player's ship
have their keys replaced by a script that fires all the time and flies from side to side."""
import os, re, subprocess, sys, time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import check

LIB = os.path.join(check.ROOT, 'lib')
ON_TIME, SOMETIMES, SLOW = 'green', 'yellow', 'red'
# case: (program, edits, what the book says happens)
CASES = {
    'g27_main_loop': ('g27_main_loop', [], ON_TIME),
    'g27_main_loop_6': ('g27_main_loop', [('SHIPS EQU 4', 'SHIPS EQU 6')], ON_TIME),
    'g27_main_loop_8': ('g27_main_loop', [('SHIPS EQU 4', 'SHIPS EQU 8')], SLOW),
    'g27_budget': ('g27_budget', [], ON_TIME),
    'g27_budget_12': ('g27_budget', [('SHIPS EQU 6', 'SHIPS EQU 12')], SLOW),
    'comet_02': ('comet_02', [], ON_TIME),
    'comet_02_40': ('comet_02', [('STARS EQU 20', 'STARS EQU 40')], ON_TIME),
    'g29_fire_delay': ('g29_fire_delay', [], ON_TIME),
    'g29_enemy_table': ('g29_enemy_table', [], ON_TIME),
    'g29_enemy_zigzag': ('g29_enemy_zigzag', [], ON_TIME),
    'g30_bullets_enemies': ('g30_bullets_enemies', [], ON_TIME),
    'g30_explode': ('g30_explode', [], ON_TIME),
    'comet_03': ('comet_03', [], ON_TIME),
    'comet_04': ('comet_04', [], ON_TIME),
    'g34_formation': ('g34_formation', [], ON_TIME),
    'g34_tuning': ('g34_tuning', [], ON_TIME),
    # without the title screen, and with ships enough to last the run
    'comet_05': ('comet_05', [('    CALL title_screen\n', ''), ('START_LIVES EQU 3', 'START_LIVES EQU 9')], ON_TIME),
    'comet_04_old_draw': ('comet_04', [('"masked_fast.asm"', '"masked.asm"')], SOMETIMES),
    'comet_03_4_aliens': ('comet_03', [('ALIENS EQU 3', 'ALIENS EQU 4'),
                                       ('aliens:\n', 'aliens:\n    DEFB 1, 70, 60, 0, 255, 0, 255, 0\n')], SLOW),
}

AUTOPILOT = '''    LD A, (ship+1)
    CP 5
    JR NC, tm_left
    LD A, 18             ; fire and right
    LD (tm_way), A
tm_left:
    LD A, (ship+1)
    CP 228
    JR C, tm_right
    LD A, 17             ; fire and left
    LD (tm_way), A
tm_right:
    LD A, (tm_way)
'''

COUNTER = '''    CALL flip
    LD A, (23672)        ; the ROM's frame counter
    LD HL, tm_last
    LD B, A
    SUB (HL)
    LD (HL), B
    CP 2
    JR C, tm_ok
    LD HL, (tm_late)
    INC HL
    LD (tm_late), HL
tm_ok:
    LD HL, (tm_loops)
    INC HL
    LD (tm_loops), HL
    LD DE, 500
    OR A
    SBC HL, DE
    JP NZ, main
    LD HL, (tm_late)
    LD A, H
    OR L
    LD B, 4              ; green: none late
    JR Z, tm_show
    LD DE, 250
    OR A
    SBC HL, DE
    LD B, 6              ; yellow: some
    JR C, tm_show
    LD B, 2              ; red: most
tm_show:
    LD A, B
    OUT (254), A
tm_done:
    HALT
    LD A, B
    OUT (254), A
    JR tm_done
tm_way:   DEFB 17
tm_last:  DEFB 0
tm_late:  DEFW 0
tm_loops: DEFW 0
'''


def build(case, out):
    name, edits, _ = CASES[case]
    src = open(f'{LIB}/{name}.asm').read()
    def sub(a, b):
        nonlocal src
        if a not in src:                                # it is in an included file: bring that one in
            for file in re.findall(r'INCLUDE "(\w+)\.asm"', src):
                text = open(f'{LIB}/{file}.asm').read()
                if a in text:
                    src = src.replace(f'    INCLUDE "{file}.asm"\n', text)
                    break
        assert a in src, (case, a)
        src = src.replace(a, b, 1)
    for a, b in edits: sub(a, b)
    sub('main:\n', '    HALT\n    LD A, (23672)\n    LD (tm_last), A\nmain:\n')
    if '"player.asm"' in src: sub('    CALL read_input\n', AUTOPILOT)
    sub('    CALL flip\n    JR main\n', COUNTER)
    path, tap = f'{out}/{case}.asm', f'{out}/{case}.tap'
    open(path, 'w').write(src)
    subprocess.run(['pasmo', '-I', LIB, '--tapbas', path, tap], check=True, capture_output=True, cwd=LIB)
    return tap


def verdict(case, out, winid, tap, timeout=60):
    """The colour the border settles on, or why there is none."""
    png = f'{out}/{case}.png'
    colours = {check.rgb(4, False): 'green', check.rgb(2, False): 'red', check.rgb(6, False): 'yellow'}
    for launch in range(check.LAUNCHES):
        fuse = subprocess.Popen([check.FUSE, *check.OPTIONS, '--machine', '128', '--no-sound', '--tape', tap],   # at normal speed
                                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            started, seen = time.time(), []
            while time.time() - started < timeout and fuse.poll() is None:
                time.sleep(1)
                window = subprocess.run([winid, str(fuse.pid)], capture_output=True, text=True, timeout=10).stdout.strip()
                if not window or subprocess.run(['screencapture', '-x', '-o', '-l', window, png],
                                                capture_output=True, timeout=10).returncode:
                    continue
                edge = check.Shot(png).at(8, 120)
                seen = [*seen[-2:], colours.get(edge)]
                # budget programs flash these colours while they work, so wait until it stays
                if len(seen) == 3 and seen[0] and len(set(seen)) == 1: return seen[0]
            if fuse.poll() is None: return 'no verdict in time'
        finally:
            fuse.kill(); fuse.wait()                # only the Fuse started here
    return 'Fuse never stayed up'


def run(out, names=()):
    """Returns the cases that did not behave as the book says."""
    os.makedirs(out, exist_ok=True)
    winid = f'{out}/winid'
    subprocess.run(['swiftc', '-O', f'{check.HERE}/winid.swift', '-o', winid], check=True)
    failed = []
    def one(case):
        got, want = verdict(case, out, winid, build(case, out)), CASES[case][2]
        if got != want: failed.append(case)
        print(f'{"PASS" if got == want else "FAIL"} frame rate {case}: {got} (want {want})', flush=True)
    with check.ThreadPoolExecutor(3) as pool:
        list(pool.map(one, names or CASES))
    return failed


if __name__ == '__main__':
    if len(sys.argv) < 2: sys.exit(__doc__)
    sys.exit(1 if run(os.path.abspath(sys.argv[1]), sys.argv[2:]) else 0)
