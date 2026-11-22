"""Tests for lib/*.asm: assemble every file, then run it on an emulated Z80 with the real
48K Spectrum ROM and check what appears on screen.  See tests/README.md."""
import os, re, subprocess, sys, tempfile
import z80

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIB = f'{ROOT}/lib'
TMP = tempfile.mkdtemp(prefix='z80beginners_')

ROM_CANDIDATES = [os.environ.get('Z80_ROM', ''),
                  '/Applications/Fuse.app/Contents/Resources/48.rom',
                  '/usr/share/spectrum-roms/48.rom', '/usr/share/fuse/48.rom', '/usr/local/share/fuse/48.rom']
ROM_PATH = next((p for p in ROM_CANDIDATES if p and os.path.exists(p)), None)
if not ROM_PATH:
    sys.exit('48K ROM not found: set Z80_ROM=/path/to/48.rom')
ROM = open(ROM_PATH, 'rb').read()
FONT = {bytes(ROM[0x3D00 + i * 8:0x3D00 + i * 8 + 8]): chr(32 + i) for i in range(96)}
RET_ADDR = 0x1000          # breakpoint address used as "return to BASIC"


# ---- assembling -------------------------------------------------------------
def pasmo_bin(name):
    """Assemble lib/<name>.asm exactly as the book says (pasmo); return the raw bytes."""
    out = f'{TMP}/{name}.bin'
    subprocess.run(['pasmo', f'{LIB}/{name}.asm', out], check=True, capture_output=True, cwd=LIB)
    return open(out, 'rb').read()

def sjasm(name, source=None):
    """Assemble with sjasmplus too (pasmo's END directive removed) and return (bytes, symbols)."""
    src = source if source is not None else open(f'{LIB}/{name}.asm').read()
    src = re.sub(r'(?im)^\s*END\b.*$', '', src)
    src = re.sub(r'(?m)^(?=[A-Z]{2,4}\b)', '    ', src)   # pasmo allows unindented instructions; sjasmplus does not
    path = f'{TMP}/{name}_sj.asm'
    open(path, 'w').write(src)
    r = subprocess.run(['sjasmplus', '--nologo', f'-I{LIB}', f'--sym={TMP}/{name}.sym', f'--raw={TMP}/{name}_sj.bin', path],
                       capture_output=True, text=True)
    assert r.returncode == 0, r.stdout + r.stderr
    sym = {}
    for l in open(f'{TMP}/{name}.sym'):
        m = re.match(r'(\w+):\s+EQU\s+0x([0-9A-Fa-f]+)', l)
        if m: sym[m.group(1)] = int(m.group(2), 16)
    return open(f'{TMP}/{name}_sj.bin', 'rb').read(), sym

def routine_image(name, extra=()):
    """For include-only files (no ORG): wrap as   ORG $8000 / RET / INCLUDE ...  Returns (bytes, symbols).
    The wrapper is assembled by pasmo (from a temp file next to lib/, so INCLUDE finds the files) and sjasmplus."""
    incs = ''.join(f'    INCLUDE "{e}.asm"\n' for e in (*extra, name))
    src = f'    ORG 0x8000\n    RET\n{incs}'
    path = f'{LIB}/_wrap_{name}.asm'
    open(path, 'w').write(src)
    try:
        r = subprocess.run(['pasmo', path, f'{TMP}/wrap_{name}.bin'], capture_output=True, text=True, cwd=LIB)
        assert r.returncode == 0, r.stdout + r.stderr
    finally:
        os.remove(path)
    code, sym = sjasm(f'wrap_{name}', src)
    assert code == open(f'{TMP}/wrap_{name}.bin', 'rb').read(), 'pasmo and sjasmplus disagree'
    return code, sym


# ---- the machine --------------------------------------------------------------
KEYROWS = {'1': (0xF7, 0x01), 'caps': (0xFE, 0x01)}      # half-row port high byte, bit to clear

class Spectrum:
    _boot = None                                   # machine state after the ROM's power-on init (done once)

    def __init__(self):
        self.m = z80.Z80Machine()
        self.v = self.m.get_state_view()
        self.key = None
        self.border = []
        self.ear = []
        self.m.set_input_callback(self._in)
        self.m.set_output_callback(self._out)
        if Spectrum._boot is None:
            self.m.set_memory_block(0, ROM)
            self.m.pc = 0
            for _ in range(400):                   # let the ROM finish its power-on init
                self.frame()
            Spectrum._boot = bytes(self.v)
        else:
            self.v[:] = Spectrum._boot
        self.border.clear(); self.ear.clear()

    def frame(self):
        """Run to the end of the 50Hz frame, then raise the ULA interrupt (wakes HALT, scans the keyboard)."""
        self.m.ticks_to_stop = 69888
        ev = self.m.run()
        if ev == 4:                                # ran a whole frame of ticks; this run just closes the frame
            ev = self.m.run()
        if ev & 8:                                 # end of frame (not a breakpoint hit)
            self.m.on_handle_active_int()

    def _in(self, port):
        if (port & 0xFF) == 0xFE and self.key in KEYROWS:
            hi, bit = KEYROWS[self.key]
            if (port >> 8) & 0xFF == hi: return 0xFF & ~bit
        return 0xFF

    def _out(self, port, val):
        if (port & 0xFF) == 0xFE:
            self.border.append(val & 7); self.ear.append(val)

    def rd(self, a): return self.v[44 + a]
    def put(self, a, d): self.m.set_memory_block(a, bytes(d))

    def run(self, code, org=0x8000, max_frames=3000, key_after=None, key=None, **regs):
        m = self.m
        self.put(org, code)
        sp = 0xFF00
        self.put(sp, [RET_ADDR & 255, RET_ADDR >> 8]); m.sp = sp
        for k, val in regs.items(): setattr(m, k, val)
        m.set_breakpoint(RET_ADDR)
        m.iff1 = m.iff2 = True                     # BASIC calls machine code with interrupts enabled
        m.pc = org
        frames = 0
        while m.pc != RET_ADDR:
            if key_after is not None and frames == key_after: self.key = key
            self.frame(); frames += 1
            assert frames <= max_frames, f'program did not return (pc={m.pc:#06x})'
        m.clear_breakpoint(RET_ADDR)
        assert m.sp == sp + 2, f'stack not balanced (sp={m.sp:#06x})'
        return frames

    def open_screen(self):
        self.run(bytes([0x3E, 2, 0xCD, 0x01, 0x16, 0xC9]))   # LD A,2 / CALL CHAN-OPEN / RET

    def text(self, rows=range(22)):
        out = []
        for r in rows:
            line = ''
            for c in range(32):
                g = bytes(self.rd(0x4000 + ((r & 0x18) << 8) + ((r & 7) << 5) + c + (l << 8)) for l in range(8))
                line += FONT.get(g, '?' if any(g) else ' ')
            out.append(line.rstrip())
        while out and not out[-1]: out.pop()
        return out


def run_program(name, **kw):
    s = Spectrum(); s.run(pasmo_bin(name), **kw); return s


RESULTS = []
def test(fn):
    try:
        fn(); RESULTS.append((fn.__name__, True, ''))
    except Exception as e:
        RESULTS.append((fn.__name__, False, f'{type(e).__name__}: {e}'))
    return fn

PROGRAMS = ['first', 'example1', 'variables', 'conditionals', 'loops', 'counter', 'test',
            'print_a_char', 'print_hello', 'print_at', 'print_block', 'wait_key', 'beep',
            'shifts', 'cond_calls', 'sixteen_bit', 'jump_table', 'block_ops', 'stack_params', 'error_codes', 'string_tools', 'wide_add', 'letter_case', 'count_bits', 'average', 'debug_bug', 'debug_bug_fixed', 'debug_bug_probe', 'arithmetic']
ROUTINES = {'debug_output': (), 'divide': (), 'assert_a_equals': ('debug_output',), 'fatal': ('debug_output',), 'debug_hex': ('debug_output',)}


# ---- assembly ---------------------------------------------------------------
@test
def every_file_assembles_with_pasmo_and_sjasmplus():
    files = sorted(f[:-4] for f in os.listdir(LIB) if f.endswith('.asm'))
    assert set(files) == set(PROGRAMS) | set(ROUTINES), set(files) ^ (set(PROGRAMS) | set(ROUTINES))
    for name in PROGRAMS:
        a = pasmo_bin(name)
        b, _ = sjasm(name)
        assert a == b, f'{name}: pasmo and sjasmplus produce different machine code'
        assert 0 < len(a) < 0x7000, name
    for name, extra in ROUTINES.items():
        routine_image(name, extra)

# ---- programs ---------------------------------------------------------------
@test
def first():
    assert run_program('first').text() == ['*']

@test
def example1():
    assert run_program('example1').text() == ['Hello!', '42', '*']

@test
def variables():
    assert run_program('variables').text() == ['Hello']

@test
def conditionals():
    assert run_program('conditionals').text() == ['a equals 10']
    # the else branch: change var_a and var_b is set accordingly
    code, sym = sjasm('conditionals')
    s = Spectrum(); b = bytearray(code); b[sym['var_a'] - 0x8000] = 7
    s.run(bytes(b))
    assert s.text() == ['a is not 10']
    assert s.rd(sym['var_b']) == 0
    s = Spectrum(); s.run(code)
    assert s.rd(sym['var_b']) == 1

@test
def loops():
    assert run_program('loops').text() == ['55', '1 2 4 8 16 32 64']

@test
def counter():
    t = run_program('counter').text()
    assert t[0] == 'Counting 0 to 20:', t
    numbers = ' '.join(' '.join(l.split()) for l in t[1:-1]).split()   # the number line wraps at 32 columns
    assert numbers == [str(i) for i in range(21)], numbers
    assert t[-1] == 'Verification PASSED', t
    assert 210 == sum(range(21))

@test
def counter_reports_a_wrong_total():
    code = bytearray(pasmo_bin('counter'))
    assert code.count(bytes([0xFE, 210])) == 1       # CP 210: the book's check against 0 + 1 + ... + 20
    code[code.index(bytes([0xFE, 210])) + 1] = 211   # expect the wrong answer, so the check must fail
    s = Spectrum(); s.run(bytes(code))
    assert s.text()[-1] == 'FAILED! total = 210', s.text()

@test
def test_program():
    assert run_program('test').text() == ['Debug output test', '42', 'Test PASSED']

@test
def print_a_char():
    assert run_program('print_a_char').text() == ['A']

@test
def print_hello():
    assert run_program('print_hello').text() == ['Hello from Z80!']

@test
def print_at():
    t = run_program('print_at').text()
    assert len(t) == 11 and t[10] == ' ' * 5 + 'X' and not any(t[:10]), t     # row 10, column 5

@test
def print_block():
    assert run_program('print_block').text() == ['Printed with one CALL!']

@test
def wait_key():
    s = Spectrum()
    s.run(pasmo_bin('wait_key'), key_after=10, key='1')
    assert s.text() == ['Press a key: 1'], s.text()

@test
def beep():
    s = Spectrum(); s.run(pasmo_bin('beep'))
    toggles = sum(1 for i in range(1, len(s.ear)) if (s.ear[i] ^ s.ear[i - 1]) & 0x10)
    assert abs(toggles - 2 * 0x40) <= 2, f'DE=0x40 cycles expected -> ~128 speaker edges, got {toggles}'

# ---- snippets quoted in the book's prose ----------------------------------------
_n = [0]
def snippet(src, run=True, **kw):
    """Assemble a code fragment from the book (ORG added, RET appended) and run it."""
    _n[0] += 1
    code, _ = sjasm(f'snip{_n[0]}', f'    ORG 0x8000\n{src}\n    RET\n')
    if not run: return code
    s = Spectrum(); s.run(code, **kw); return s

@test
def book_memory_fill_leaves_attributes_alone():
    s = snippet("    LD HL, 16384\n    LD DE, 16385\n    LD BC, 6143\n    LD (HL), 255\n    LDIR")
    assert all(s.rd(0x4000 + i) == 255 for i in range(6144))
    assert s.rd(0x5800) == 0x38, 'attribute byte must be untouched'

@test
def book_djnz_with_b_zero_runs_256_times():
    s = snippet("    LD B, 0\n    LD DE, 0\nl:  INC DE\n    DJNZ l")
    assert s.m.de == 256
    s = snippet("    LD B, 1\n    LD DE, 0\nl:  INC DE\n    DJNZ l")
    assert s.m.de == 1

@test
def book_memory_operand_forms():
    s = snippet("    LD HL, 0x9000\n    LD (HL), 5\n    DEC (HL)\n    LD A, 4\n    CP (HL)")
    assert s.rd(0x9000) == 4 and s.m.f & 0x40, 'DEC (HL) and CP (HL) exist'
    # an absolute address is not a memory operand for CP: it assembles as CP n (opcode 0xFE), not CP (HL) (0xBE)
    assert snippet("    CP (0x9000)", run=False)[0] == 0xFE

@test
def book_halt_resumes_after_interrupt():
    s = Spectrum(); frames = s.run(snippet("    HALT", run=False))
    assert 1 <= frames <= 3, frames

@test
def book_keyboard_snippet():
    src = "    LD A, 0xFE\n    IN A, (0xFE)\n    BIT 0, A"
    assert not snippet(src).m.f & 0x40, 'no key pressed -> bit 0 is 1 -> Z clear'
    s = Spectrum(); s.key = 'caps'
    s.run(snippet(src, run=False)); assert s.m.f & 0x40, 'CAPS SHIFT pressed -> bit 0 is 0 -> Z set'

@test
def book_cls_addresses():
    open2 = [0x3E, 2, 0xCD, 0x01, 0x16]                      # LD A,2 / CALL CHAN-OPEN
    def prog(addr, reopen):
        return bytes(open2 + [0x3E, ord('X'), 0xD7, 0xCD, addr & 255, addr >> 8] + (open2 if reopen else [])
                     + [0x3E, ord('Y'), 0xD7, 0xC9])
    s = Spectrum(); s.run(prog(0x0DAF, False)); assert s.text() == ['Y'], s.text()       # cleared, cursor home
    s = Spectrum(); s.run(prog(0x0D6B, False)); assert s.text(range(24))[23] == 'Y'      # lower screen still selected
    s = Spectrum(); s.run(prog(0x0D6B, True)); assert s.text() == ['Y'], s.text()        # fine after reopening channel 2

# ---- reusable routines -------------------------------------------------------
def call(name, extra, label, setup=None, open_screen=True, **regs):
    """Load the routine file at $8000 and CALL <label> with the given registers."""
    code, sym = routine_image(name, extra)
    s = Spectrum()
    if open_screen: s.open_screen()
    s.put(0x8000, code)
    if setup: setup(s)
    s.run(bytes([0xCD]) + sym[label].to_bytes(2, 'little') + b'\xC9', org=0xF000, **regs)
    return s

@test
def debug_output():
    for v in (0, 1, 9, 10, 42, 99, 100, 199, 200, 255):
        s = call('debug_output', (), 'print_number', a=v)
        assert s.text() == [str(v)], (v, s.text())
    s = call('debug_output', (), 'print_string', setup=lambda s: s.put(0x9000, b'Hi there\x00'), hl=0x9000)
    assert s.text() == ['Hi there']
    s = call('debug_output', (), 'print_string', setup=lambda s: s.put(0x9000, b'\x00'), hl=0x9000)
    assert s.text() == []
    assert call('debug_output', (), 'print_char', a=ord('Z')).text() == ['Z']
    # debug_init opens channel 2, so later RST 0x10 output lands on the main screen
    s = call('debug_output', (), 'debug_init', open_screen=False)
    s.run(bytes([0x3E, ord('Q'), 0xD7, 0xC9]))
    assert s.text() == ['Q']

@test
def divide():
    for a in range(0, 256, 17):
        for b in range(0, 256, 13):
            s = call('divide', (), 'divide', a=a, b=b)
            carry = s.m.f & 1
            if b == 0:
                assert carry == 1, ('divide by zero must set carry', a)
            else:
                assert carry == 0 and s.m.a == a // b, (a, b, s.m.a, carry)
    for a, b in [(255, 1), (255, 255), (0, 5), (1, 2), (200, 3), (100, 100)]:
        s = call('divide', (), 'divide', a=a, b=b)
        assert s.m.a == a // b and not s.m.f & 1, (a, b)

@test
def assert_a_equals():
    assert call('assert_a_equals', ('debug_output',), 'assert_a_equals', a=7, b=7).text() == [], 'passing assert prints nothing'
    assert call('assert_a_equals', ('debug_output',), 'assert_a_equals', a=9, b=7).text() == ['ASSERT FAIL! A = 9']


# ---- programs added for the later chapters ---------------------------------------
@test
def shifts():
    assert run_program('shifts').text() == ['x10:    70', 'double: 2 88', 'half:   6', 'sra:    254']

@test
def cond_calls():
    assert run_program('cond_calls').text() == ['a=', 'b=9', 'c=5']

@test
def sixteen_bit():
    code, sym = sjasm('sixteen_bit')
    s = Spectrum(); s.run(code)
    assert s.text() == ['counter ok', '500 >= 300', '2 1', '5', 'bc zero'], s.text()
    assert s.rd(sym['counter']) | s.rd(sym['counter'] + 1) << 8 == 1001, 'LD (counter), HL stores low byte first'

@test
def jump_table():
    assert run_program('jump_table').text() == ['zero one two']

@test
def block_ops():
    code, sym = sjasm('block_ops')
    s = Spectrum(); s.run(code)
    assert s.text() == ['copy:  ABCDE', 'find:  World', 'miss:  ?', 'shift: 1 1 2 3 4 5'], s.text()
    assert bytes(s.rd(sym['dest'] + i) for i in range(6)) == b'ABCDE\x00'
    assert bytes(s.rd(sym['buf'] + i) for i in range(6)) == bytes([1, 1, 2, 3, 4, 5])

@test
def stack_params():
    s = run_program('stack_params')              # run() also asserts that SP comes back balanced
    assert s.text() == ['30']

@test
def error_codes():
    assert run_program('error_codes').text() == ['index ok', 'index out of range']

@test
def fatal():
    code, sym = routine_image('fatal', ('debug_output',))
    s = Spectrum(); s.open_screen(); s.put(0x8000, code); s.put(0x9000, b'Fatal error\x00')
    m = s.m; m.sp = 0xFF00; m.iff1 = m.iff2 = True; m.hl = 0x9000
    s.put(0xF000, bytes([0xCD]) + sym['fatal'].to_bytes(2, 'little'))
    m.pc = 0xF000
    for _ in range(10): s.frame()
    assert s.text() == ['Fatal error']
    halt_pc = m.pc
    for _ in range(10): s.frame()
    assert m.pc == halt_pc and not m.iff1, 'fatal must stop for good with interrupts off'


@test
def string_tools():
    code, sym = sjasm('string_tools')
    s = Spectrum(); s.run(code)
    assert s.text() == ['text: hello world', 'U: HELLO WORLD', 'L: 11', 'S: 1', 'X: unknown command', 'errors: 1'], s.text()
    assert bytes(s.rd(sym['original'] + i) for i in range(11)) == b'hello world', 'the original must be untouched'
    assert bytes(s.rd(sym['buffer'] + i) for i in range(12)) == b'HELLO WORLD\x00'


@test
def wide_add():
    code, sym = sjasm('wide_add')
    def le32(v): return list((v & 0xFFFFFFFF).to_bytes(4, 'little'))
    for x, y in [(100000, 50000), (0xFFFF, 1), (0xFFFFFFFF, 1), (70000, 70000), (1, 0xFFFF), (50000, 100000), (0, 0), (12345678, 87654321)]:
        b = bytearray(code)
        for i, v in enumerate(le32(x)): b[sym['num1'] - 0x8000 + i] = v
        for i, v in enumerate(le32(y)): b[sym['num2'] - 0x8000 + i] = v
        s = Spectrum(); s.run(bytes(b))
        got = lambda name: int.from_bytes(bytes(s.rd(sym[name] + i) for i in range(4)), 'little')
        assert got('sum') == (x + y) & 0xFFFFFFFF, (x, y, got('sum'))
        assert got('difference') == (x - y) & 0xFFFFFFFF, (x, y, got('difference'))
    assert s.text() == ['32-bit add and subtract done']


@test
def letter_case():
    assert run_program('letter_case').text() == ['AND:    A', 'OR:     a', 'XOR:    a', 'CPL:    H', 'RES:    A', 'SET:    a', 'BIT:    lower', 'memory: Hello']


@test
def book_neg_is_cpl_then_inc():
    code = snippet("    LD B, A\n    NEG\n    LD C, A\n    LD A, B\n    CPL\n    INC A", run=False)
    for v in range(256):
        m = Spectrum(); m.run(code, a=v)
        assert m.m.c == m.m.a == (256 - v) & 255, v
    assert (Spectrum().run(code, a=5) is not None)


@test
def count_bits():
    code, sym = sjasm('count_bits')
    for v in (0, 1, 0xB5, 0xFF, 0x80, 0x55):
        b = bytearray(code); i = b.index(bytes([0x3E, 0xB5]))      # LD A, %10110101
        b[i + 1] = v
        s = Spectrum(); s.run(bytes(b))
        assert s.text() == [str(bin(v).count('1'))], (v, s.text())

@test
def average():
    assert run_program('average').text() == ['100 / 4: 25', '50 / 0:  error', '255 / 2: error', '9 / 3:   3']

@test
def debug_bug_shows_the_clobbered_pointer():
    bad = run_program('debug_bug').text()
    assert bad == ['1 0 128 0 128'], bad                      # the output the book quotes
    assert run_program('debug_bug_fixed').text() == ['1 2 3 4 5']
    probe = run_program('debug_bug_probe').text()
    assert probe[0] == '1 5CA2', probe                         # HL no longer points into the table

@test
def debug_hex():
    for v in range(256):
        s = call('debug_hex', ('debug_output',), 'print_hex', a=v)
        assert s.text() == ['%02X' % v], (v, s.text())
    data = b'Hello\x00\xff'
    s = call('debug_hex', ('debug_output',), 'dump', setup=lambda s: s.put(0x9000, data), hl=0x9000, b=len(data))
    assert s.text() == ['48 65 6C 6C 6F 00 FF'], s.text()
    s = call('debug_hex', ('debug_output',), 'dump', setup=lambda s: s.put(0x9000, data), hl=0x9000, b=1)
    assert s.text() == ['48'], s.text()


@test
def arithmetic():
    assert run_program('arithmetic').text() == ['26', '44']
    src = open(f'{LIB}/arithmetic.asm').read()
    for a, b, c in [(10, 5, 4), (0, 0, 0), (50, 20, 7), (1, 2, 3), (100, 100, 1)]:     # check the working against Python
        v = src.replace('LD A, 10 ', 'LD A, %d ' % a, 1).replace('LD B, 5 ', 'LD B, %d ' % b, 1).replace('LD B, 4 ', 'LD B, %d ' % c, 1)
        code, _ = sjasm('arithmetic_variant', v)
        s = Spectrum(); s.run(code)
        assert s.text()[0] == str(((a + b) * 2 - c) & 255), (a, b, c, s.text())


if __name__ == '__main__':
    only = sys.argv[1:]
    bad = 0
    for name, ok, msg in RESULTS:
        if only and name not in only: continue
        print(('PASS ' if ok else 'FAIL ') + name + ('' if ok else '  -> ' + msg))
        bad += not ok
    print(f'\n{len(RESULTS) - bad}/{len(RESULTS)} passed')
    sys.exit(1 if bad else 0)
