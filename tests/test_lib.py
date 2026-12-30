"""Tests for lib/*.asm: assemble every file, then run it on an emulated Z80 with the real
Spectrum ROM and check what appears on screen.  Programs named gNN_* run on an emulated 128K, everything
else on a 48K.  See tests/README.md."""
import html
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
KEYROWS = {'1': (0xF7, 0x01), 'caps': (0xFE, 0x01),       # half-row port high byte, bit to clear
           'o': (0xDF, 0x02), 'p': (0xDF, 0x01), 'q': (0xFB, 0x01), 'a': (0xFD, 0x01), 'space': (0x7F, 0x01)}

class Spectrum:
    _boot = None                                   # machine state after the ROM's power-on init (done once)
    TSTATES = 69888                                # per 50Hz frame
    STACK = 0xFF00                                 # where run() puts the stack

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
        self.m.ticks_to_stop = self.TSTATES
        ev = self.m.run()
        if ev == 4:                                # ran a whole frame of ticks; this run just closes the frame
            ev = self.m.run()
        if ev & 8:                                 # end of frame (not a breakpoint hit)
            self.m.on_handle_active_int()

    def _in(self, port):
        value = 0xFF
        if (port & 0xFF) == 0xFE and self.key:       # self.key: one key name, or several held together
            for key in ([self.key] if isinstance(self.key, str) else self.key):
                hi, bit = KEYROWS[key]
                if (port >> 8) & 0xFF == hi: value &= ~bit
        return value

    def _out(self, port, val):
        if (port & 0xFF) == 0xFE:
            self.border.append(val & 7); self.ear.append(val)

    def rd(self, a): return self.v[44 + a]
    def put(self, a, d): self.m.set_memory_block(a, bytes(d))

    def run(self, code, org=0x8000, max_frames=3000, key_after=None, key=None, **regs):
        m = self.m
        self.put(org, code)
        sp = self.STACK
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

    def run_frames(self, n, code=None, org=0x8000):
        """For programs that never return: start `code` (or carry on where we are) and run n frames."""
        if code is not None:
            self.put(org, code)
            self.m.sp = self.STACK; self.m.iff1 = self.m.iff2 = True; self.m.pc = org
        for _ in range(n):
            self.frame()

    def open_screen(self):
        self.run(bytes([0x3E, 2, 0xCD, 0x01, 0x16, 0xC9]))   # LD A,2 / CALL CHAN-OPEN / RET

    def text(self, rows=range(22), rd=None):
        rd = rd or self.rd
        out = []
        for r in rows:
            line = ''
            for c in range(32):
                g = bytes(rd(0x4000 + ((r & 0x18) << 8) + ((r & 7) << 5) + c + (l << 8)) for l in range(8))
                line += FONT.get(g, '?' if any(g) else ' ')
            out.append(line.rstrip())
        while out and not out[-1]: out.pop()
        return out


class Spectrum128(Spectrum):
    """A 128K Spectrum as a tape program started with USR sees it: the 48K BASIC ROM (ROM 1) and RAM bank 0
    paged in, screen 0 (bank 5) showing.  Adds paging on port $7FFD, the second screen (bank 7), the AY
    sound chip and a Kempston joystick.

    The z80 package has flat memory, so paging copies 16K in and out of $C000.  Banks 5 and 2 are also
    visible at $4000 and $8000 and a copy cannot keep two views in step, so paging them in at $C000 is
    reported as a fault."""
    TSTATES = 70908
    STACK = 0x7FF0                                 # below $8000, as the tape loader's CLEAR 32767 leaves it
    BANKM = 0x5B5C

    def __init__(self):
        roms = [f'{os.path.dirname(ROM_PATH)}/128-{n}.rom' for n in (0, 1)]
        roms = [os.environ.get(f'Z80_ROM128_{n}', p) for n, p in enumerate(roms)]
        missing = [p for p in roms if not os.path.exists(p)]
        if missing:
            raise RuntimeError(f'128K ROM not found: {missing[0]} (set Z80_ROM128_0 and Z80_ROM128_1)')
        self.roms = [open(p, 'rb').read() for p in roms]
        self.port_7ffd = None                      # set after the 48K boot, which must not page anything
        super().__init__()
        self.banks = [bytearray(0x4000) for _ in range(8)]   # only current for banks not mapped in
        self.port_7ffd = 0x10
        self.ay, self.ay_selected, self.ay_log = [0] * 16, 0, []   # log entries: (frame, register, value)
        self.kempston = 0                          # bits 0-4: right left down up fire, 1 = pressed
        self.frames = 0
        self.fault = None
        self.m.set_memory_block(0, self.roms[1])
        self.put(self.BANKM, [0x10])

    paged = property(lambda self: self.port_7ffd & 7)
    screen_bank = property(lambda self: 7 if self.port_7ffd & 8 else 5)

    def bank(self, n):
        """The 16K contents of RAM bank n, wherever it currently lives."""
        base = 0x4000 if n == 5 else 0x8000 if n == 2 else 0xC000 if n == self.paged else None
        return bytes(self.banks[n]) if base is None else bytes(self.v[44 + base:44 + base + 0x4000])

    def text(self, rows=range(22), screen=None):
        """Text on the screen being displayed, or on `screen` (bank 5 or 7)."""
        data = self.bank(screen or self.screen_bank)
        return super().text(rows, rd=lambda a: data[a - 0x4000])

    def _page(self, val):
        if self.port_7ffd & 0x20:
            self.fault = 'wrote to port $7FFD after paging was locked (bit 5)'
            return
        old, new = self.paged, val & 7
        if new in (5, 2):
            self.fault = f'paged bank {new} in at $C000, which this emulator cannot do'
            return
        if new != old:
            self.banks[old][:] = self.v[44 + 0xC000:44 + 0x10000]
            self.put(0xC000, self.banks[new])
        if (val ^ self.port_7ffd) & 0x10:
            self.put(0, self.roms[val >> 4 & 1])
        self.port_7ffd = val

    def _in(self, port):
        if port & 0xC002 == 0xC000: return self.ay[self.ay_selected]
        if port & 0xFF == 0x1F: return self.kempston
        return super()._in(port)

    def _out(self, port, val):
        super()._out(port, val)
        if self.port_7ffd is None: return
        if port & 0x8002 == 0:
            self._page(val)
        elif port & 0xC002 == 0xC000:
            self.ay_selected = val & 15
        elif port & 0xC002 == 0x8000:
            self.ay[self.ay_selected] = val
            self.ay_log.append((self.frames, self.ay_selected, val))

    def frame(self):
        super().frame()
        if self.port_7ffd is not None:
            self.frames += 1
            assert not self.fault, self.fault


def machine_for(name):
    return Spectrum128 if re.match(r'(g\d\d|comet)_', name) else Spectrum


def load_program(name, frames=600, folder=LIB, tap=None):
    """Build the .tap as the book says (pasmo --tapbas), type LOAD "" at the BASIC prompt and let the loader
    run it. The ROM's tape-reading routine is replaced by copying each block straight into memory."""
    if tap is None:
        tap = f'{TMP}/{name}.tap'
        subprocess.run(['pasmo', '--tapbas', f'{folder}/{name}.asm', tap], check=True, capture_output=True, cwd=LIB)
    data, blocks, i = open(tap, 'rb').read(), [], 0
    while i < len(data):
        n = data[i] | data[i + 1] << 8
        blocks.append(data[i + 2:i + 2 + n]); i += 2 + n
    s = machine_for(name)(); m = s.m
    keys = [0xEF, 34, 34, 13]                          # LOAD "" ENTER
    LD_BYTES, LAST_K, FLAGS = 0x0556, 0x5C08, 0x5C3B
    m.set_breakpoint(LD_BYTES)
    done = 0
    while done < frames:
        if done > 5 and keys and not s.rd(FLAGS) & 0x20:
            s.put(LAST_K, [keys.pop(0)]); s.put(FLAGS, [s.rd(FLAGS) | 0x20])
        m.ticks_to_stop = s.TSTATES
        ev = m.run()
        if ev == 4: ev = m.run()
        if ev & 8:
            m.on_handle_active_int(); done += 1
        elif m.pc == LD_BYTES:
            want, block = m.de, blocks.pop(0)
            s.put(m.ix, block[1:1 + want])
            ret = s.rd(m.sp) | s.rd(m.sp + 1) << 8
            m.sp += 2; m.pc = ret; m.ix = (m.ix + want) & 0xFFFF; m.de = 0; m.f |= 1
    assert not blocks, 'the loader did not read the whole tape'
    return s

def loaded_output(name):
    """What the program itself printed: the screen without the loader's Bytes: line and BASIC's report."""
    lines = [l for l in load_program(name).text(range(24)) if l]
    assert lines[0].startswith('Bytes:') and lines[-1].startswith('0 OK'), lines
    return lines[1:-1]

def run_program(name, **kw):
    s = machine_for(name)(); s.run(pasmo_bin(name), **kw); return s


RESULTS = []
def test(fn):
    if __name__ != '__main__': return fn       # imported for the emulator alone: run nothing
    try:
        fn(); RESULTS.append((fn.__name__, True, ''))
    except Exception as e:
        RESULTS.append((fn.__name__, False, f'{type(e).__name__}: {e}'))
    return fn

PROGRAMS = ['colour', 'first', 'example1', 'variables', 'conditionals', 'loops', 'marks', 'test',
            'print_a_char', 'print_hello', 'print_at', 'print_block', 'wait_key', 'beep',
            'shifts', 'cond_calls', 'sixteen_bit', 'jump_table', 'block_ops', 'stack_params', 'error_codes', 'string_tools', 'wide_add', 'letter_case', 'count_bits', 'average', 'debug_bug', 'debug_bug_fixed', 'debug_bug_probe', 'arithmetic',
            'signed_overflow', 'mul8', 'bcd_add', 'hex_digit_daa', 'inline_param', 'queue', 'linked_list', 'parity', 'sort', 'list_add', 'array_stats', 'checksum',
            'string_length', 'string_compare', 'frame_wait', 'im2_tick', 'delay', 'key_scan', 'bitbang_tx', 'debug_table_bug', 'debug_table_bug_fixed', 'reg_dump', 'asm_tips', 'div8', 'array_append', 'ascii_digit', 'double_it', 'add_numbers', 'debug_loop', 'structures',
            'g17_border_red', 'g17_border_return', 'g17_border_rom', 'g17_border_cycle', 'g17_border_slow', 'g18_cls_blue', 'g18_attr_byte', 'g18_attr_row', 'g18_attr_fill', 'g18_attr_xy', 'g18_colour_bits', 'g19_print_char', 'g19_print_at', 'g19_print_ink', 'g19_udg_one', 'g19_udg_xy', 'g19_udg_big', 'g19_zxe_udg', 'g20_plot_one', 'g20_plot_line', 'g20_plot_sprite_row', 'g20_plot_sprite', 'g20_plot_slow', 'g21_move_smear', 'g21_move_erase', 'g21_move_halt', 'g21_move_vars', 'g21_move_bounce', 'g22_key_one', 'g22_key_move', 'g22_key_edges', 'g22_key_four', 'g22_read_input', 'g22_kempston', 'comet_01', 'g23_byte', 'g23_fill_slow', 'g23_char_down', 'g23_next_line', 'g23_scr_addr', 'g24_sprite8', 'g24_sprite16', 'g24_compare', 'g24_erase', 'g24_xor', 'g24_colour', 'g25_shift_one', 'g25_shift_sprite', 'g25_shift16', 'g25_preshift_make', 'g25_preshift_draw', 'g25_zxe_sprite', 'g26_overwrite_problem', 'g26_or_problem', 'g26_mask_one', 'g26_mask_sprite', 'g26_anim_two', 'g26_anim_delay', 'g26_anim_bank', 'g27_page_bank', 'g27_show_shadow', 'g27_flip', 'g27_draw_hidden', 'g27_erase_trail', 'g27_erase_two', 'g27_main_loop', 'g27_budget', 'g28_star_one', 'g28_star_table', 'g28_random', 'g28_parallax', 'comet_02', 'g29_bullet_one', 'g29_bullet_move', 'g29_bullet_table', 'g29_fire_delay', 'g29_enemy_one', 'g29_enemy_table', 'g29_enemy_zigzag', 'g29_enemy_home', 'g30_hit_point', 'g30_hit_box', 'g30_hit_fair', 'g30_bullets_enemies', 'g30_explode', 'comet_03', 'g31_ay_note', 'g31_ay_write', 'g31_ay_off', 'g31_ay_pitch', 'g31_ay_channels', 'g31_ay_noise', 'g31_sfx_laser', 'g31_sfx_boom', 'g32_tune_table', 'g32_tune_frame', 'g32_zxe_play', 'g32_music_sfx', 'g32_drums', 'comet_04', 'g33_score_rom', 'g33_score_digits', 'g33_font', 'g33_panel', 'g33_lives', 'g33_title', 'g33_wait_fire', 'g33_states', 'g33_hiscore', 'g34_wave_timer', 'g34_wave_script', 'g34_formation', 'g34_harder', 'g34_tuning', 'comet_05']
BANK0 = {'comet_05'}            # tapes that also fill RAM bank 0
ROUTINES = {'debug_output': (), 'divide': (), 'assert_a_equals': ('debug_output',), 'fatal': ('debug_output',), 'debug_hex': ('debug_output',), 'ship_data': (), 'input': (), 'screen': (), 'masked': ('screen', 'fighter_sprite'), 'ship_sprite': (), 'fighter_sprite': (), 'screen128': (), 'plot': ('screen',), 'random': (), 'objects': ('screen128',), 'bullet_sprite': (), 'alien_sprite': (),
            'player': ('objects', 'masked', 'screen128', 'fighter_sprite'), 'bullet': ('objects', 'screen128', 'bullet_sprite'),
            'shots': ('objects', 'screen128', 'bullet_sprite', 'bullet'), 'alien': ('objects', 'masked', 'screen128', 'fighter_sprite', 'alien_sprite'),
            'boom_sprite': (), 'ay': (), 'square': (), 'theme_lib': (), 'beat_lib': (), 'masked_fast': ('screen128', 'fighter_sprite'), 'sfx': ('beat_lib',), 'tuning': (), 'level': (), 'title_bank': ('screen128', 'input'),
            # waves.asm takes its enemy table and numbers from the program: here, those of the game
            'waves': ('tuning', 'level', 'hits', 'boom', 'boom_sprite', 'player', 'bullet_sprite', 'bullet', 'shots',
                      'alien', 'objects', 'masked', 'screen128', 'fighter_sprite', 'alien_sprite'), 'font': ('screen128',), 'title': ('screen128', 'input'),
            'panel': ('font', 'screen128', 'player', 'objects', 'masked', 'fighter_sprite'),
            'game': ('panel', 'font', 'player', 'alien', 'objects', 'input', 'masked', 'screen128', 'fighter_sprite', 'alien_sprite'), 'boom': ('objects', 'masked', 'screen128', 'fighter_sprite', 'alien_sprite', 'alien', 'boom_sprite'), 'stars': ('screen128', 'plot', 'random'),
            'hits': ('objects', 'masked', 'screen128', 'fighter_sprite', 'alien_sprite', 'alien', 'boom_sprite', 'boom', 'player', 'bullet_sprite', 'bullet', 'shots')}


# ---- assembly ---------------------------------------------------------------
@test
def every_file_assembles_with_pasmo_and_sjasmplus():
    files = sorted(f[:-4] for f in os.listdir(LIB) if f.endswith('.asm'))
    assert set(files) == set(PROGRAMS) | set(ROUTINES), set(files) ^ (set(PROGRAMS) | set(ROUTINES))
    for name in PROGRAMS:
        a = pasmo_bin(name)
        b, _ = sjasm(name)
        assert a == b, f'{name}: pasmo and sjasmplus produce different machine code'
        limit = 0x4000 if machine_for(name) is Spectrum128 else 0x7000   # 128K: stay clear of the paged bank
        if name in BANK0:                                  # code below $C000, the picture from $C000 in bank 0
            _, sym = sjasm(name)
            assert sym['title_scr'] == 0xC000 and len(a) == 0x4000 + 6912, name
            limit = 0x4000 + 6913
        assert 0 < len(a) < limit, name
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
def double_it():
    assert run_program('double_it').text() == ['10']

@test
def add_numbers():
    assert run_program('add_numbers').text() == ['30']

@test
def debug_loop():
    assert run_program('debug_loop').text() == ['5 4 3 2 1']

@test
def structures():
    assert run_program('structures').text() == ['9 100', '100']

@test
def marks():
    t = run_program('marks').text()
    assert t == ['total: 416', 'average: 69 remainder 2', 'highest: 91', 'passed: 4', 'total check PASSED'], t

@test
def marks_reports_a_wrong_total():
    code = bytearray(pasmo_bin('marks'))
    data = bytes([67, 82, 45, 91, 58, 73])
    assert code.count(data) == 1
    code[code.index(data)] = 68                      # change one mark: the hand-worked total no longer matches
    s = Spectrum(); s.run(bytes(code))
    assert s.text()[-1] == 'total check FAILED', s.text()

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
def colour():
    s = Spectrum()
    s.run(pasmo_bin('colour'))
    assert s.rd(0x594C) == 87, 'bright red paper, white ink at row 10, column 12'
    assert s.rd(0x594B) == s.rd(0x594D) == 0x38, 'neighbouring cells untouched'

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
def string_tools_with_empty_text():
    src = open(os.path.join(LIB, 'string_tools.asm')).read()
    assert src.count('"hello world", 0') == 1
    s = Spectrum(); s.run(sjasm('string_empty', src.replace('"hello world", 0', '0'))[0])
    assert s.text()[1:4] == ['U:', 'L: 0', 'S: 0'], s.text()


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
def every_program_has_an_entry_point():
    # without END <address>, pasmo --tapbas builds a loader that loads the code but never runs it
    for name in PROGRAMS:
        src = open(f'{LIB}/{name}.asm').read()
        assert re.search(r'(?mi)^\s+END\s+0x8000\b', src), name

@test
def debug_bug_shows_the_clobbered_pointer():
    bad = loaded_output('debug_bug')                          # the values depend on how it was loaded
    assert bad == ['1 0 34 0 34'], bad                        # the output the book quotes
    assert loaded_output('debug_bug_fixed') == ['1 2 3 4 5']
    probe = loaded_output('debug_bug_probe')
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


# ---- additions: flags, arithmetic, BCD, structures, interrupts, input, debugging ----
@test
def signed_overflow():
    assert run_program('signed_overflow').text() == ['positive', 'negative', 'overflow', 'overflow']

@test
def mul8():
    assert run_program('mul8').text() == ['1 181', '156 64']
    code, sym = sjasm('mul8')
    for a, e in [(0, 0), (1, 255), (255, 255), (13, 11), (128, 2), (7, 0), (100, 3)]:
        s = Spectrum(); s.open_screen(); s.put(0x8000, code)
        s.run(bytes([0xCD]) + sym['mul8'].to_bytes(2, 'little') + b'\xC9', org=0xF000, a=a, e=e)
        assert s.m.hl == a * e, (a, e, s.m.hl)

@test
def bcd_add():
    assert run_program('bcd_add').text() == ['091233']
    code, sym = sjasm('bcd_add')
    def bcd(n): return bytes(((n // 10 ** (2 * i + 1)) % 10) << 4 | (n // 10 ** (2 * i)) % 10 for i in range(3))
    for x, y in [(1, 1), (999999 - 1, 1), (45, 55), (123456, 654321), (9, 1), (0, 0), (500000, 500000)]:
        b = bytearray(code)
        b[sym['price'] - 0x8000:sym['price'] - 0x8000 + 3] = bcd(x)
        b[sym['extra'] - 0x8000:sym['extra'] - 0x8000 + 3] = bcd(y)
        s = Spectrum(); s.run(bytes(b))
        got = bytes(s.rd(sym['price'] + i) for i in range(3))
        assert got == bcd((x + y) % 1000000), (x, y, got.hex())

@test
def hex_digit_daa():
    assert run_program('hex_digit_daa').text() == ['0123456789ABCDEF']

@test
def inline_param():
    assert run_program('inline_param').text() == ['Hello, inline!', '18 52']

@test
def queue():
    assert run_program('queue').text() == ['7 8 9 empty']

@test
def sort():
    assert run_program('sort').text() == ['9 3 7 3 8 1', '1 3 3 7 8 9']
    code, sym = sjasm('sort')
    import random
    random.seed(3)
    for n in (0, 1, 2, 3, 6, 20):
        data = [random.randrange(256) for _ in range(n)]
        s = Spectrum(); s.put(0x9000, bytes(data)); s.open_screen(); s.put(0x8000, code)
        s.run(bytes([0xCD]) + sym['sort'].to_bytes(2, 'little') + b'\xC9', org=0xF000, hl=0x9000, b=n)
        assert [s.rd(0x9000 + i) for i in range(n)] == sorted(data), data
    # equal elements must not make it loop for ever
    s = Spectrum(); s.put(0x9000, bytes([5, 5, 5, 5])); s.open_screen(); s.put(0x8000, code)
    s.run(bytes([0xCD]) + sym['sort'].to_bytes(2, 'little') + b'\xC9', org=0xF000, hl=0x9000, b=4)

@test
def list_add():
    assert run_program('list_add').text() == ['4: 4 9 7 2']

@test
def array_stats():
    data = [23, 4, 91, 17, 60]
    x = 0
    for d in data: x ^= d
    assert run_program('array_stats').text() == [f'{max(data)} {min(data)}']
    code, sym = sjasm('checksum')
    assert code[sym['saved_sum'] - 0x8000] == x, x
    for changed, expected in ((False, 'data ok'), (True, 'data changed')):
        image = bytearray(code)
        image[sym['data'] - 0x8000] ^= changed
        s = Spectrum(); s.run(bytes(image))
        assert s.text() == [expected], s.text()

@test
def string_length():
    assert run_program('string_length').text() == ['5 5']

@test
def string_compare():
    assert run_program('string_compare').text() == ['different', 'same']

@test
def parity():
    assert run_program('parity').text() == ['195 65']

@test
def div8():
    assert run_program('div8').text() == ['14 2', '25 5']
    code, sym = sjasm('div8')
    for n, d in [(0, 1), (255, 1), (255, 255), (255, 129), (254, 255), (200, 200), (128, 3), (1, 255), (100, 7), (255, 10), (77, 100), (250, 127)]:
        s = Spectrum(); s.put(0x8000, code)
        s.run(bytes([0xCD]) + sym['div8'].to_bytes(2, 'little') + b'\xC9', org=0xF000, d=n, c=d)
        assert (s.m.d, s.m.a) == divmod(n, d), (n, d, s.m.d, s.m.a)

@test
def linked_list():
    assert run_program('linked_list').text() == ['9 8 7']

@test
def array_append():
    assert run_program('array_append').text() == ['4 60']

@test
def ascii_digit():
    assert run_program('ascii_digit').text() == ['7 0 9 ? ? ?']

@test
def frame_wait():
    assert run_program('frame_wait').text() == ['10']

@test
def im2_tick():
    s = run_program('im2_tick')
    assert s.text() == ['5'], s.text()

@test
def delay():
    s = Spectrum(); frames = s.run(pasmo_bin('delay'))
    assert s.text() == ['Waiting... done', '77'], s.text()
    assert 5 <= frames <= 8, frames

@test
def key_scan():
    s = Spectrum(); s.run(pasmo_bin('key_scan'), key_after=5, key='1')
    assert s.text() == ['15'], s.text()
    s = Spectrum(); s.run(pasmo_bin('key_scan'), key_after=5, key='caps')
    assert s.text() == ['0'], s.text()

@test
def bitbang_tx():
    s = Spectrum(); s.run(pasmo_bin('bitbang_tx'))
    bits = [(v >> 4) & 1 for v in s.ear]
    assert bits == [0] + [(0xA5 >> i) & 1 for i in range(8)] + [1], bits

@test
def debug_table_bug():
    assert run_program('debug_table_bug').text() == ['28 31 31 0']
    assert run_program('debug_table_bug_fixed').text() == ['31 28 30 31']
    # the intermediate version in the book: off-by-one fixed, table typo still there
    src = open(f'{LIB}/debug_table_bug.asm').read().replace('    LD HL, month_days\n', '    LD HL, month_days\n    DEC A\n', 1)
    code, _ = sjasm('debug_table_bug_step', src)
    s = Spectrum(); s.run(code)
    assert s.text() == ['31 28 31 31'], s.text()

@test
def reg_dump():
    assert run_program('reg_dump').text() == ['12 3456 789A BCDE', '12 3456 789A BCDE']

@test
def book_conditional_jump_table():
    # CP n leaves carry set when A < n and zero when A = n: check the jump choices the book lists
    for a in (9, 10, 11):
        for jp, want in (('JR C', a < 10), ('JR Z', a == 10), ('JR NC', a >= 10)):
            code = snippet(f"    LD B, 0\n    CP 10\n    {jp}, hit\n    JR done\nhit: LD B, 1\ndone: LD A, B", run=False)
            s = Spectrum(); s.run(code, a=a)
            assert s.m.a == int(want), (a, jp)

@test
def book_sbc_a_a_and_add_hl_hl():
    code = snippet("    SBC A, A", run=False)
    for c, want in ((0, 0), (1, 255)):
        s = Spectrum(); s.run(code, a=77, f=c); assert s.m.a == want
    code = snippet("    ADD HL, HL", run=False)
    s = Spectrum(); s.run(code, hl=0x4321); assert s.m.hl == 0x8642

@test
def book_ix_bit_ops():
    code = snippet("    LD IX, 0x9000\n    SET 3, (IX+2)\n    RES 0, (IX+2)\n    BIT 3, (IX+2)\n    LD A, 0\n    JR Z, no\n    LD A, 1\nno:", run=False)
    s = Spectrum(); s.put(0x9002, [0x01]); s.run(code)
    assert s.rd(0x9002) == 0x08 and s.m.a == 1


@test
def asm_tips():
    assert run_program('asm_tips').text() == ['OK', 'debug is on', '5', '52']
    src = open(f'{LIB}/asm_tips.asm').read().replace('DEBUG   EQU 1', 'DEBUG   EQU 0')
    code, _ = sjasm('asm_tips_nodebug', src)
    assert b'debug is on' not in code, 'the message text must be left out too'
    s = Spectrum(); s.run(code)
    assert s.text() == ['OK', '5', '52'], s.text()
    # DEFL and ELSE: pasmo and sjasmplus must agree
    frag = "    ORG 0x8000\ncount DEFL 3\n    LD A, count\ncount DEFL count + 1\n    LD B, count\n    IF count > 3\n    LD C, 1\n    ELSE\n    LD C, 2\n    ENDIF\n    RET\n    END 0x8000\n"
    open(f'{TMP}/frag.asm', 'w').write(frag)
    subprocess.run(['pasmo', f'{TMP}/frag.asm', f'{TMP}/frag.bin'], check=True, capture_output=True)
    sj, _ = sjasm('frag2', frag)
    assert open(f'{TMP}/frag.bin', 'rb').read() == sj == bytes([0x3E, 3, 6, 4, 0x0E, 1, 0xC9])

@test
def book_sign_extend_and_rld():
    code = snippet("    LD L, A\n    RLA\n    SBC A, A\n    LD H, A", run=False)
    for v in range(256):
        s = Spectrum(); s.run(code, a=v)
        assert s.m.hl == ((v - 256 if v > 127 else v) & 0xFFFF) & 0xFF00 | v, v
    code = snippet("    LD HL, 0x9000\n    RLD", run=False)
    s = Spectrum(); s.put(0x9000, [0x47]); s.run(code, a=0x05)
    assert s.rd(0x9000) == 0x75 and s.m.a == 0x04
    code = snippet("    LD HL, 0x9000\n    RRD", run=False)
    s = Spectrum(); s.put(0x9000, [0x75]); s.run(code, a=0x04)
    assert s.rd(0x9000) == 0x47 and s.m.a == 0x05

@test
def book_signed_compare():
    code = snippet("    CP B\n    JP PE, flipped\n    JP M, is_less\n    JR not_less\nflipped:\n    JP P, is_less\nnot_less:\n    LD C, 0\n    JR done\nis_less:\n    LD C, 1\ndone:", run=False)
    sg = lambda v: v - 256 if v > 127 else v
    for a in range(0, 256, 5):
        for b in range(0, 256, 7):
            s = Spectrum(); s.run(code, a=a, b=b)
            assert s.m.c == int(sg(a) < sg(b)), (a, b)

@test
def book_sp_and_index_jumps():
    code = snippet("    LD (0x9000), SP\n    LD HL, 0x1234\n    LD SP, HL\n    LD SP, (0x9000)\n    LD IX, here\n    JP (IX)\n    LD A, 1\nhere:", run=False)
    s = Spectrum(); s.run(code, a=7)
    assert s.m.a == 7                       # the LD A,1 was jumped over, and the stack came back

@test
def book_interrupt_state_save():
    # LD A,I copies IFF2 into P/V: the "put interrupts back as you found them" fragment
    body = "    LD A, I\n    JP PE, read_ok\n    LD A, I\nread_ok:\n    PUSH AF\n    DI\n    POP AF\n    JP PO, stay_off\n    EI\nstay_off:"
    code = snippet(body, run=False)
    s = Spectrum(); s.run(code)
    assert s.m.iff1, 'interrupts were on before, so they must be on after'

@test
def list_add_stops_when_the_list_is_full():
    src = open(os.path.join(LIB, 'list_add.asm')).read()
    body = src[src.index('add_unique:'):src.index('INCLUDE')]
    code, sym = sjasm('listfull', "    ORG 0x8000\n    LD B, 17\nfill: LD A, B\n    PUSH BC\n    CALL add_unique\n    POP BC\n"
                      "    DJNZ fill\n    SBC A, A\n    RET\n" + body)
    s = Spectrum(); s.run(code)
    assert s.rd(sym['list_len']) == 16, 'the 17th value must not be added'
    assert s.m.a == 255, 'carry set when the list is full'

@test
def send_byte_returns_with_interrupts_on():
    s = Spectrum(); s.run(pasmo_bin('bitbang_tx'))
    assert s.m.iff1

@test
def book_jump_table_fragment_prints_one():
    book = open(os.path.join(LIB, '..', 'z80_book.html')).read()
    pres = [html.unescape(re.sub(r'<[^>]+>', '', x)) for x in re.findall(r'<pre><code>(.*?)</code></pre>', book, re.S)]
    jr_version, = [x for x in pres if 'CALL dispatch' in x and 'ORG' not in x]
    table_version, = [x for x in pres if x.startswith('dispatch:') and 'DW case0' in x]
    # the address table replaces dispatch and table, and keeps the rest
    head = jr_version[:jr_version.index('dispatch:\n')]
    cases = jr_version[jr_version.index('case0:\n'):]
    for frag in (jr_version, head + table_version + '\n' + cases):
        code, _ = sjasm('jtfrag', '    ORG 0x8000\n    CALL debug_init\n' + frag + '\n    INCLUDE "debug_output.asm"\n')
        s = Spectrum(); s.run(code)
        assert s.text() == ['one'], s.text()

# ---- graphics and games, chapters 17-20 ------------------------------------------
def forever(name, frames=5):
    s = Spectrum128(); s.run_frames(frames, pasmo_bin(name)); return s

def cell(s, row, col):
    """The 8 pixel bytes of one character cell."""
    return bytes(s.rd(0x4000 + ((row & 0x18) << 8) + ((row & 7) << 5) + col + (l << 8)) for l in range(8))

def dots(s):
    """Every set pixel as (x, y), with y counted as PLOT does: up from the bottom of the upper screen."""
    return {(c * 8 + b, 175 - (r * 8 + l)) for r in range(22) for c in range(32)
            for l, v in enumerate(cell(s, r, c)) for b in range(8) if v & (0x80 >> b)}

def attrs(s, row, col, n=1):
    return [s.rd(0x5800 + row * 32 + col + i) for i in range(n)]

SHIP = bytes([0x18, 0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x66, 0x42])

def ship_dots(x, y):
    return {(x + b, y - l) for l, v in enumerate(SHIP) for b in range(8) if v & (0x80 >> b)}

@test
def g17_borders():
    assert forever('g17_border_red').border == [2]
    assert run_program('g17_border_return').border == [2]
    s = run_program('g17_border_rom')
    assert s.border[-1] == 4 and s.rd(0x5C48) == 0x20, 'BORDCR keeps green'
    assert forever('g17_border_cycle', 1).border[:10] == [0, 1, 2, 3, 4, 5, 6, 7, 0, 1]
    s = forever('g17_border_slow', 1)
    assert s.border == [1]
    s.run_frames(49); assert s.border == [1], 'still waiting after 49 frames'
    s.run_frames(2); assert s.border == [1, 2]

@test
def g18_cls_and_single_squares():
    s = run_program('g18_cls_blue')
    assert set(s.rd(a) for a in range(0x5800, 0x5800 + 22 * 32)) == {0x0F}
    s = run_program('g18_attr_byte')
    assert attrs(s, 0, 0, 2) == [0x10, 0x38]
    s = run_program('g18_attr_row')
    assert attrs(s, 0, 0, 33) == [0x20] * 32 + [0x38]
    s = run_program('g18_attr_fill')
    assert [s.rd(a) for a in range(0x5800, 0x5B00)] == [0x08] * 768
    assert s.rd(0x5B00) == s._boot[44 + 0x5B00], 'nothing written past the attributes'
    s = run_program('g18_attr_xy')
    assert attrs(s, 10, 11, 3) == [0x38, 0x30, 0x38]
    s = run_program('g18_colour_bits')
    assert attrs(s, 0, 0, 3) == [0x46, 0x70, 0x87]

@test
def g19_printing():
    assert run_program('g19_print_char').text() == ['A']
    t = run_program('g19_print_at').text()
    assert len(t) == 11 and t[10] == ' ' * 15 + '*' and not any(t[:10]), t
    s = run_program('g19_print_ink')
    assert s.text() == ['*'] and attrs(s, 0, 0, 2) == [0x06, 0x07]

@test
def g19_udgs():
    assert cell(run_program('g19_udg_one'), 0, 0) == SHIP
    s = run_program('g19_udg_xy')
    assert all(cell(s, r, c) == SHIP for r, c in ((5, 3), (10, 15), (18, 28)))
    art = bytes.fromhex('0101030206070f1b' '8080c04060e0f0d8' '3b7bfffdcf86040a' 'dcdeffbff3612050')
    for name, attr in (('g19_udg_big', 0x38), ('g19_zxe_udg', 0x45)):
        s = run_program(name)
        got = b''.join(cell(s, r, c) for r, c in ((10, 15), (10, 16), (11, 15), (11, 16)))
        assert got == art, name
        assert attrs(s, 10, 15, 2) == [attr, attr], name

@test
def g20_plotting():
    assert dots(run_program('g20_plot_one')) == {(128, 88)}
    assert dots(run_program('g20_plot_line')) == {(x, 88) for x in range(256)}
    assert dots(run_program('g20_plot_sprite_row')) == {(124 + i, 88) for i, bit in enumerate('10110101') if bit == '1'}
    assert dots(run_program('g20_plot_sprite')) == ship_dots(124, 92)

@test
def g20_drawing_shows_as_a_red_border():
    s = forever('g20_plot_slow', 8)
    assert s.border[:4] == [2, 0, 2, 0], s.border
    assert dots(s) == ship_dots(124, 92)

@test
def g20_one_ship_takes_over_a_third_of_a_frame():
    """The figure quoted in the book: about 26,000 T-states, so three would not fit in one frame."""
    s = Spectrum128(); m = s.m
    s.put(0x8000, pasmo_bin('g20_plot_sprite'))
    _, sym = sjasm('g20_plot_sprite')
    s.put(s.STACK, [RET_ADDR & 255, RET_ADDR >> 8]); m.sp = s.STACK; m.pc = sym['plot_sprite']
    m.set_breakpoint(RET_ADDR); m.ticks_to_stop = 1_000_000; m.run()
    assert m.pc == RET_ADDR
    taken = 1_000_000 - m.ticks_to_stop
    assert 25_000 < taken < 27_000 and 3 * taken > s.TSTATES, taken


# Programs the book shows only as changes to the one before
CHANGES_ONLY = {'g22_key_edges': 'g22_key_move', 'g22_key_four': 'g22_key_edges', 'g22_read_input': 'g22_key_four',
                'g22_kempston': 'g22_read_input'}

@test
def g_listings_in_the_book_match_lib():
    book = open(os.path.join(ROOT, 'z80_book.html')).read()
    pres = [html.unescape(re.sub(r'<[^>]+>', '', x)) for x in re.findall(r'<pre><code>(.*?)</code></pre>', book, re.S)]
    def code(text): return [' '.join(l.split(';')[0].split()) for l in text.split('\n') if l.split(';')[0].strip()]
    listings = [code(x) for x in pres]
    wrong = [n for n in PROGRAMS if machine_for(n) is Spectrum128 and n not in CHANGES_ONLY
             and code(open(f'{LIB}/{n}.asm').read()) not in listings]
    assert not wrong, f'no matching listing: {wrong}'
    # chapter 19 also shows the data lines of the editor's export
    data = [l for l in code(open(f'{LIB}/ship_data.asm').read()) if l.startswith(('ship_sprite', 'defb'))]
    assert data in listings, 'the ship data shown in the book differs from lib/ship_data.asm'
    for name in ('input', 'screen', 'screen128', 'masked', 'plot', 'random', 'objects', 'player', 'bullet', 'shots', 'alien', 'boom', 'stars', 'hits', 'ay', 'square', 'masked_fast', 'sfx', 'font', 'panel', 'game', 'title', 'waves', 'level', 'tuning', 'title_bank'):
        assert code(open(f'{LIB}/{name}.asm').read()) in listings, f'{name}.asm is not shown in the book'

# ---- the book and lib/, chapters 1-16 ------------------------------------------
def book_listings():
    book = open(os.path.join(ROOT, 'z80_book.html')).read()
    return [code_lines(html.unescape(re.sub(r'<[^>]+>', '', x))) for x in re.findall(r'<pre><code>(.*?)</code></pre>', book, re.S)]

def code_lines(text):
    """Code only: comments and spacing are allowed to differ."""
    return [' '.join(l.split(';')[0].split()) for l in text.split('\n') if l.split(';')[0].strip()]

def lib_lines(name):
    return code_lines(open(f'{LIB}/{name}.asm').read())

@test
def g_changes_in_the_book_make_the_next_program():
    """Every listing in such a section is in the program, and every line new since the last one is in a listing."""
    book = open(os.path.join(ROOT, 'z80_book.html')).read()
    for name, base in CHANGES_ONLY.items():
        section = book.split(f'<h3 id="{name.replace("_", "-")}">')[1].split('<h3 ')[0]
        new, old = lib_lines(name), lib_lines(base)
        covered = set()
        for pre in re.findall(r'<pre><code>(.*?)</code></pre>', section, re.S):
            part = code_lines(html.unescape(re.sub(r'<[^>]+>', '', pre)))
            at = [i for i in range(len(new)) if new[i:i + len(part)] == part]
            assert at, (name, 'this is not in the program', part)
            covered.update(range(at[0], at[0] + len(part)))
        rest = iter(old)                                   # the other lines must be the old ones, in order
        for k, l in enumerate(new):
            assert k in covered or l in rest, (name, 'the book does not show', new[k:k + 4])

@test
def g_listings_in_the_book_are_named():
    """The file name above each listing from chapter 17 on, and every file that is shown whole has one."""
    book = open(os.path.join(ROOT, 'z80_book.html')).read()
    book = book[book.index('<h1 id="17-'):]
    named = set()
    for name, pre in re.findall(r'<p class="filename">(\w+)\.asm</p>\n<pre><code>(.*?)</code></pre>', book, re.S):
        assert code_lines(html.unescape(re.sub(r'<[^>]+>', '', pre))) == lib_lines(name), name
        named.add(name)
    wanted = {n for n in PROGRAMS if machine_for(n) is Spectrum128 and n not in CHANGES_ONLY}
    assert wanted <= named, wanted - named


SCAFFOLD = {'ORG 0x8000', 'CALL debug_init', 'RET', 'INCLUDE "debug_output.asm"', 'END 0x8000'}

# Programs the book shows only in fragments, with the lines of lib/ it leaves out. If this test fails, either
# the book and lib/ have drifted apart (fix that) or a line was left out on purpose (record it here).
NOT_SHOWN = {
    'shifts': ['LD HL, label_x10', 'LD HL, label_double', 'LD HL, label_half', 'LD HL, label_sra', 'label_x10: DB "x10: ", 0', 'label_double: DB "double: ", 0', 'label_half: DB "half: ", 0', 'label_sra: DB "sra: ", 0'],
    'cond_calls': ['LD HL, label_a', 'CALL print_if_nonzero', 'LD HL, label_b', 'CALL print_if_nonzero', 'LD HL, label_c', 'label_a: DB "a=", 0', 'label_b: DB "b=", 0', 'label_c: DB "c=", 0'],
    'sixteen_bit': ['JR compare_done', 'different:', 'compare_done:', 'LD HL, 500', 'LD DE, 300', 'JR C, smaller', 'LD HL, msg_ge', 'JR cmp_print', 'smaller:', 'LD HL, msg_lt', 'cmp_print:', 'LD HL, 1', 'LD DE, 2', 'LD BC, 9', 'LD BC, 1', 'JR NZ, not_zero', 'LD HL, msg_bc_zero', 'not_zero:', 'msg_equal: DB "counter ok", 0', 'msg_different: DB "counter wrong", 0', 'msg_ge: DB "500 >= 300", 0', 'msg_lt: DB "500 < 300", 0', 'msg_bc_zero: DB "bc zero", 0'],
    'block_ops': ['LD HL, label_copy', 'LD HL, dest', 'LD HL, label_find', 'JR find_done', 'not_found:', 'find_done:', 'LD HL, label_miss', "LD A, 'z'", 'JR Z, miss_found', 'miss_found:', 'LD HL, label_shift', 'LD HL, buf', 'shift_loop:', 'DJNZ shift_loop', 'label_copy: DB "copy: ", 0', 'label_find: DB "find: ", 0', 'label_miss: DB "miss: ", 0', 'label_shift: DB "shift: ", 0'],
    'error_codes': ['JR first_done', 'report_error:', 'LD HL, msg_bad', 'first_done:', 'JR NZ, report_error2', 'JR second_done', 'report_error2:', 'LD HL, msg_bad', 'second_done:', 'msg_ok: DB "index ok", 0', 'msg_bad: DB "index out of range", 0'],
    'wide_add': ['difference: DS 4', 'msg_done: DB "32-bit add and subtract done", 0'],
    'letter_case': ['LD HL, label_and', 'LD HL, label_or', 'LD HL, label_xor', 'LD HL, label_cpl', 'LD HL, label_res', 'LD HL, label_set', 'LD HL, label_bit', "LD A, 'q'", 'JR Z, is_upper', 'LD HL, msg_lower', 'JR show_case', 'is_upper:', 'LD HL, msg_upper', 'show_case:', 'LD HL, label_mem', 'label_and: DB "AND: ", 0', 'label_or: DB "OR: ", 0', 'label_xor: DB "XOR: ", 0', 'label_cpl: DB "CPL: ", 0', 'label_res: DB "RES: ", 0', 'label_set: DB "SET: ", 0', 'label_bit: DB "BIT: ", 0', 'label_mem: DB "memory: ", 0', 'msg_upper: DB "upper", 0', 'msg_lower: DB "lower", 0'],
    'average': ['LD HL, label_1', 'CALL show_average', 'LD HL, label_2', 'LD A, 50', 'CALL show_average', 'LD HL, label_3', 'CALL show_average', 'LD HL, label_4', 'CALL show_average', 'show_average:', 'JR C, show_error', 'JR show_done', 'show_error:', 'LD HL, msg_error', 'show_done:', 'label_1: DB "100 / 4: ", 0', 'label_2: DB "50 / 0: ", 0', 'label_3: DB "255 / 2: ", 0', 'label_4: DB "9 / 3: ", 0', 'msg_error: DB "error", 0', 'INCLUDE "divide.asm"'],
    'structures': ['LD (IX+PLAYER_HP), 10', 'LD A, (player1 + PLAYER_HP)', 'LD A, (player1 + PLAYER_X)', 'LD A, (players + 3 * PLAYER_SIZE + PLAYER_HP)'],
}

@test
def every_complete_listing_in_the_book_is_a_lib_file():
    files = [lib_lines(n) for n in PROGRAMS]
    whole = [x for x in book_listings() if any(l.startswith('ORG ') for l in x) and any(l.startswith('END ') for l in x)]
    assert len(whole) >= 60, len(whole)
    wrong = [x[:4] for x in whole if x not in files]
    assert not wrong, wrong

@test
def fragment_programs_leave_out_only_the_recorded_lines():
    listings = book_listings()
    shown = {l for x in listings for l in x}
    wrong = {}
    for name in (*PROGRAMS, *ROUTINES):
        if machine_for(name) is Spectrum128 or name in ('ship_data', 'input', 'screen', 'screen128', 'masked', 'ship_sprite', 'fighter_sprite', 'plot', 'random', 'bullet_sprite', 'alien_sprite', 'objects', 'player', 'bullet', 'shots', 'alien', 'boom_sprite', 'boom', 'stars', 'hits', 'ay', 'square', 'theme_lib', 'beat_lib', 'masked_fast', 'sfx', 'font', 'panel', 'game', 'title', 'waves', 'level', 'tuning', 'title_bank'): continue   # tested with the game chapters
        lines = lib_lines(name)
        missing = [] if lines in listings else [l for l in lines if l not in shown and l not in SCAFFOLD]
        if missing != NOT_SHOWN.get(name, []): wrong[name] = missing
    assert not wrong, wrong

@test
def string_tools_listings_join_up_into_the_lib_file():
    listings = book_listings()
    start = next(i for i, x in enumerate(listings) if x and x[0].startswith('ORG') and lib_lines('string_tools')[:len(x)] == x)
    assert sum(listings[start:start + 4], []) == lib_lines('string_tools')


# ---- the "Try" exercises of chapters 17-20 --------------------------------------
def variant(name, *changes, frames=None):
    """lib/<name>.asm with the reader's edit made, then run. `frames` for programs that never return."""
    src = open(f'{LIB}/{name}.asm').read()
    for old, new in changes:
        assert old in src, (name, old)
        src = src.replace(old, new, 1)
    _n[0] += 1
    code, sym = sjasm(f'try{_n[0]}', src)
    s = Spectrum128()
    if frames: s.run_frames(frames, code)
    else: s.run(code)
    return s

TRIES = {}
def tries(name):
    def add(fn):
        TRIES[name] = fn
        fn.__name__ = f'try_{name}'
        return test(fn)
    return add

@tries('g17_border_red')
def _():
    assert variant('g17_border_red', ('LD A, 2', 'LD A, 5'), frames=3).border == [5]

@tries('g17_border_return')
def _():
    # "press a key": on the 48K ROM here; the 128K is checked by tests/fuse/key_after_return.py
    s = load_program('g17_border_return')
    s.border.clear(); s.put(0x5C08, [13]); s.put(0x5C3B, [s.rd(0x5C3B) | 0x20]); s.run_frames(50)
    assert s.border and s.border[-1] == 7, s.border

@tries('g17_border_rom')
def _():
    s = variant('g17_border_rom', ('LD A, 4', 'LD A, 1'))
    assert s.border[-1] == 1 and (s.rd(0x5C48) >> 3) & 7 == 1

@tries('g17_border_cycle')
def _():
    s = variant('g17_border_cycle', ('    INC A\n', '    INC A\n    INC A\n'), frames=1)
    assert s.border[:6] == [0, 2, 4, 6, 0, 2]

@tries('g17_border_slow')
def _():
    s = variant('g17_border_slow', ('LD B, 50', 'LD B, 5'), frames=1)
    s.run_frames(25)
    assert s.border == [1, 2, 3, 4, 5, 6], s.border

@tries('g18_cls_blue')
def _():
    assert variant('g18_cls_blue', ('0x0F', '0x17')).rd(0x5800) == 0x17

@tries('g18_attr_byte')
def _():
    s = variant('g18_attr_byte', ('(0x5800)', '(0x581F)'))
    assert attrs(s, 0, 30, 2) == [0x38, 0x10]

@tries('g18_attr_row')
def _():
    s = variant('g18_attr_row', ('LD B, 32', 'LD B, 64'))
    assert attrs(s, 0, 0, 65) == [0x20] * 64 + [0x38]

@tries('g18_attr_fill')
def _():
    s = variant('g18_attr_fill', ('0x5800', '0x5820'), ('0x5801', '0x5821'), ('767', '735'))
    assert attrs(s, 0, 0, 32) == [0x38] * 32 and attrs(s, 1, 0, 736) == [0x08] * 736
    assert s.rd(0x5B00) == s._boot[44 + 0x5B00]

@tries('g18_attr_xy')
def _():
    s = variant('g18_attr_xy', ('    LD (HL), 0x30        ; yellow paper\n',
                                '    LD (HL), 0x30\n    LD B, 2\n    LD C, 3\n    CALL attr_addr\n    LD (HL), 0x10\n'))
    assert attrs(s, 10, 12) == [0x30] and attrs(s, 2, 3) == [0x10]

@tries('g18_colour_bits')
def _():
    assert attrs(variant('g18_colour_bits', ('%01110000', '%00110000')), 0, 1) == [0x30]

@tries('g19_print_char')
def _():
    s = variant('g19_print_char', ("    LD A, 'A'\n    RST 0x10             ; ROM: print the character in A\n",
                                   "    LD A, 'J'\n    RST 0x10\n    LD A, 'S'\n    RST 0x10\n"))
    assert s.text() == ['JS']

@tries('g19_print_at')
def _():
    for row, col in ((0, 0), (0, 31), (21, 0), (21, 31)):
        t = variant('g19_print_at', ('LD A, 10', f'LD A, {row}'), ('LD A, 15', f'LD A, {col}')).text()
        assert t[row] == ' ' * col + '*', (row, col, t)

@tries('g19_print_ink')
def _():
    s = variant('g19_print_ink', ('LD A, 16 ', 'LD A, 17 '))
    assert attrs(s, 0, 0) == [0x37], 'yellow paper, white ink'

@tries('g19_udg_one')
def _():
    s = variant('g19_udg_one', ('%11011011', '%10011001'), ('%01100110', '%11100111'))
    assert cell(s, 0, 0) == bytes([0x18, 0x18, 0x3C, 0x7E, 0x99, 0xFF, 0xE7, 0x42])

@tries('g19_udg_xy')
def _():
    old = open(f'{LIB}/g19_udg_xy.asm').read()
    calls = old[old.index('    LD B, 5  '):old.index('    RET\n')]
    s = variant('g19_udg_xy', (calls, '    LD B, 4\n    LD C, 2\nfive:\n    CALL draw_udg\n    INC C\n    LD A, C\n'
                                      '    CP 7\n    JR NZ, five\n'))
    assert [cell(s, 4, c) == SHIP for c in range(1, 8)] == [False] + [True] * 5 + [False]

@tries('g19_udg_big')
def _():
    plain, swapped = run_program('g19_udg_big'), variant('g19_udg_big', ('LD E, 144', 'LD E, 145'), ('LD E, 145            ; top right', 'LD E, 144'))
    assert cell(swapped, 10, 15) == cell(plain, 10, 16) and cell(swapped, 10, 16) == cell(plain, 10, 15)

@tries('g19_zxe_udg')
def _():
    data = open(f'{LIB}/ship_data.asm').read()
    assert '$01,$01,$03' in data
    s = variant('g19_zxe_udg', ('    INCLUDE "ship_data.asm"\n', data.replace('$01,$01,$03', '$FF,$FF,$FF')))
    assert cell(s, 10, 15)[:3] == bytes([255] * 3), 'the new drawing, with the program unchanged'

@tries('g20_plot_one')
def _():
    assert dots(variant('g20_plot_one', ('LD C, 128', 'LD C, 0'), ('LD B, 88', 'LD B, 0'))) == {(0, 0)}

@tries('g20_plot_line')
def _():
    s = variant('g20_plot_line', ('LD B, 88', 'LD B, C'), ('    JR NZ, line', '    LD A, C\n    CP 176\n    JR NZ, line'))
    assert dots(s) == {(i, i) for i in range(176)}

@tries('g20_plot_sprite_row')
def _():
    s = variant('g20_plot_sprite_row', ('%10110101', '%11111111'))
    assert dots(s) == {(124 + i, 88) for i in range(8)}

@tries('g20_plot_sprite')
def _():
    assert dots(variant('g20_plot_sprite', ('LD A, 124', 'LD A, 125'))) == ship_dots(125, 92)

def red_band_tstates(calls):
    """T-states between the OUT that turns the border red and the one that turns it black."""
    src = open(f'{LIB}/g20_plot_slow.asm').read()
    one = '    CALL plot_sprite\n'
    assert src.count(one) == 1
    _n[0] += 1
    code, _ = sjasm(f'band{_n[0]}', src.replace(one, one * calls))
    red = 0x8000 + code.index(bytes([0x3E, 2, 0xD3, 0xFE])) + 2
    black = 0x8000 + code.index(bytes([0xAF, 0xD3, 0xFE])) + 1
    s = Spectrum128(); m = s.m
    s.put(0x8000, code); m.sp = s.STACK; m.iff1 = m.iff2 = False; m.pc = 0x8000 + code.index(bytes([0x76])) + 1
    m.set_breakpoint(red); m.ticks_to_stop = 1_000_000; m.run(); assert m.pc == red
    m.clear_breakpoint(red); m.set_breakpoint(black); m.ticks_to_stop = 1_000_000; m.run(); assert m.pc == black
    return 1_000_000 - m.ticks_to_stop

@tries('g20_plot_slow')
def _():
    once, twice = red_band_tstates(1), red_band_tstates(2)
    assert 1.9 * once < twice < 2.1 * once and twice < Spectrum128.TSTATES, (once, twice)

# ---- chapters 21 and 22: movement and controls ----------------------------------
def start(name, *changes, frames=4):
    """lib/<name>.asm, with any edits, started and left running."""
    return variant(name, *changes, frames=frames)

def ships(s):
    """(row, column) of every square showing the 8x8 ship."""
    return [(r, c) for r in range(22) for c in range(32) if cell(s, r, c) == SHIP]

def hold(s, keys, frames):
    s.key = keys; s.run_frames(frames); s.key = None
    s.run_frames(1)

def track(s, frames):
    seen = []
    for _ in range(frames):
        s.run_frames(1); seen.append(ships(s))
    return seen

@test
def g21_moving():
    assert ships(run_program('g21_move_smear')) == [(10, c) for c in range(32)]
    assert ships(run_program('g21_move_erase')) == [(10, 31)]
    s = start('g21_move_halt', frames=1)
    seen = track(s, 40)
    assert all(len(x) == 1 and x[0][0] == 10 for x in seen), 'exactly one ship at the end of every frame'
    columns = [x[0][1] for x in seen]
    assert columns[-1] == 31 and all(b - a in (0, 1) for a, b in zip(columns, columns[1:]))
    assert ships(run_program('g21_move_halt')) == [(10, 31)]
    assert ships(run_program('g21_move_vars')) == [(20, 31)]

@test
def g21_bounce():
    columns = [x[0][1] for x in track(start('g21_move_bounce'), 150) if len(x) == 1 and x[0][0] == 20]
    assert len(columns) == 150 and max(columns) == 31 and min(columns) == 0
    assert all(abs(b - a) == 1 for a, b in zip(columns, columns[1:])), 'one column every frame'

@test
def g22_one_key():
    s = start('g22_key_one')
    assert s.border[-1] == 0
    for keys, colour in (('p', 2), (None, 0), ('o', 0)):
        s.key = keys; s.run_frames(2)
        assert s.border[-1] == colour, keys

@test
def g22_o_and_p_move_the_ship():
    for name in ('g22_key_move', 'g22_key_edges', 'g22_key_four', 'g22_read_input', 'g22_kempston'):
        s = start(name)
        assert ships(s) == [(10, 15)], name
        hold(s, 'p', 3)
        assert ships(s)[0][1] in (18, 19) and ships(s)[0][0] == 10, (name, ships(s))
        hold(s, 'o', 6)
        assert ships(s)[0][1] in (11, 12, 13) and len(ships(s)) == 1, (name, ships(s))

@test
def g22_the_edges_stop_the_ship():
    for name in ('g22_key_edges', 'g22_key_four', 'g22_read_input', 'g22_kempston'):
        s = start(name)
        hold(s, 'o', 40); assert ships(s) == [(10, 0)], name
        hold(s, 'p', 40); assert ships(s) == [(10, 31)], name
    for name in ('g22_key_four', 'g22_read_input', 'g22_kempston'):
        s = start(name)
        hold(s, 'q', 30); assert ships(s) == [(0, 15)], name
        hold(s, 'a', 30); assert ships(s) == [(21, 15)], name

@test
def g22_fire_shows_red():
    for name in ('g22_read_input', 'g22_kempston'):
        s = start(name)
        s.key = 'space'; s.run_frames(3); assert s.border[-1] == 2, name
        s.key = None; s.run_frames(3); assert s.border[-1] == 0, name

def stick(s, value, frames=3):
    s.kempston = value; s.run_frames(frames); s.kempston = 0; s.run_frames(1)

@test
def g22_kempston_joystick():
    s = start('g22_kempston')
    for value, rows, columns in ((1, 0, 1), (2, 0, -1), (4, 1, 0), (8, -1, 0)):   # right left down up
        (r, c), = ships(s)
        stick(s, value)
        (r2, c2), = ships(s)
        assert ((r2 > r) - (r2 < r), (c2 > c) - (c2 < c)) == (rows, columns), value
    s.kempston = 16; s.run_frames(2); assert s.border[-1] == 2, 'fire'
    s = start('g22_kempston')
    s.kempston = 0xFF; s.run_frames(20)                       # no interface plugged in
    assert ships(s) == [(10, 15)] and s.border[-1] == 0

# the 16x16 ship of comet_01
ART = bytes.fromhex('0101030206070f1b' '8080c04060e0f0d8' '3b7bfffdcf86040a' 'dcdeffbff3612050')

def big_ships(s):
    return [(r, c) for r in range(21) for c in range(31)
            if b''.join(cell(s, r + y, c + x) for y in (0, 1) for x in (0, 1)) == ART]

def only_ship(s):
    """Its position, having checked nothing else is drawn."""
    (r, c), = big_ships(s)
    drawn = {(y, x) for y in range(22) for x in range(32) if any(cell(s, y, x))}
    assert drawn == {(r, c), (r, c + 1), (r + 1, c), (r + 1, c + 1)}, drawn
    return r, c

@test
def comet_01_flies_with_keys_and_joystick():
    s = start('comet_01', frames=8)
    assert only_ship(s) == (18, 15) and s.border[-1] == 0 and set(attrs(s, 0, 0, 704)) == {0x45}
    for keys, joystick, want in (('o', 2, (18, 14)), ('p', 1, (18, 16)), ('q', 8, (17, 15)), ('a', 4, (19, 15)),
                                 (('o', 'q'), 10, (17, 14))):
        for held, value in ((keys, 0), (None, joystick)):
            s = start('comet_01', frames=8)
            s.key, s.kempston = held, value
            while only_ship(s) == (18, 15): s.run_frames(1)
            assert only_ship(s) == want, (keys, joystick, only_ship(s))
    for keys, want in (('o', (18, 0)), ('p', (18, 30)), ('q', (0, 15)), ('a', (20, 15))):
        s = start('comet_01'); hold(s, keys, 120)
        assert only_ship(s) == want, keys
    s = start('comet_01'); s.key = 'space'; s.run_frames(30)
    assert only_ship(s) == (18, 15), 'fire does nothing yet'

@test
def comet_01_steps_every_three_frames():
    s = start('comet_01', frames=8); s.key = 'o'
    columns = []
    for _ in range(31):
        s.run_frames(1); columns.append(only_ship(s)[1])
    assert columns[0] - columns[-1] == 10, columns

@tries('g21_move_smear')
def _():
    assert ships(variant('g21_move_smear', ('LD B, 10', 'LD B, 3'))) == [(3, c) for c in range(32)]

@tries('g21_move_erase')
def _():
    s = variant('g21_move_erase', ('    CALL erase_udg       ; rub out the old one\n', ''))
    assert ships(s) == [(10, c) for c in range(32)]

def frames_to_reach(s, column, limit=200):
    for n in range(limit):
        if ships(s) and ships(s)[0][1] == column: return n
        s.run_frames(1)
    raise AssertionError('never got there')

@tries('g21_move_halt')
def _():
    once = frames_to_reach(start('g21_move_halt', frames=1), 31)
    twice = frames_to_reach(start('g21_move_halt', ('    HALT  ', '    HALT\n    HALT  '), frames=1), 31)
    assert 1.8 * once <= twice <= 2.2 * once, (once, twice)

@tries('g21_move_vars')
def _():
    s = variant('g21_move_vars', ('INC (HL) ', 'DEC (HL) '), ('CP 31', 'CP 0'), ('ship_col: DEFB 0', 'ship_col: DEFB 31'))
    assert ships(s) == [(20, 0)]

@tries('g21_move_bounce')
def _():
    s = start('g21_move_bounce', ('    HALT\n', '    HALT\n    HALT\n'))
    columns = [x[0][1] for x in track(s, 40) if x]
    assert 18 <= columns[-1] - columns[0] <= 21, columns

@tries('g22_key_one')
def _():
    s = start('g22_key_one', ('BIT 0, A', 'BIT 1, A'))
    s.key = 'o'; s.run_frames(2); assert s.border[-1] == 2

@tries('g22_key_move')
def _():
    # hold a key until the ship leaves the screen: the ROM stops the program with an error
    for key, column in (('p', 31), ('o', 0)):
        s = load_program('g22_key_move')
        s.key = key; s.run_frames(20); s.key = None; s.run_frames(20)
        report = ' '.join(s.text(range(22, 24)))
        assert 'out of range' in report, (key, report)

@tries('g22_key_edges')
def _():
    s = start('g22_key_edges', ('CP 31', 'CP 20'))
    hold(s, 'p', 30); assert ships(s) == [(10, 20)]

@tries('g22_key_four')
def _():
    s = start('g22_key_four')
    hold(s, ('o', 'q'), 4)
    (r, c), = ships(s)
    assert r < 10 and c < 15 and 10 - r == 15 - c

@tries('g22_read_input')
def _():
    s = start('g22_read_input', ('LD A, 2              ; red', 'LD A, 4              ; green'))
    s.key = 'space'; s.run_frames(3); assert s.border[-1] == 4

@tries('g22_kempston')
def _():
    s = start('g22_kempston', ('    BIT 1, A\n    JR Z, joy_right', '    BIT 0, A\n    JR Z, joy_right'),
              ('joy_right:\n    BIT 0, A', 'joy_right:\n    BIT 1, A'))
    stick(s, 1); assert ships(s)[0][1] < 15, 'right now goes left'

@tries('comet_01')
def _():
    s = start('comet_01', ('SHIP_DELAY EQU 3', 'SHIP_DELAY EQU 1'), frames=8); s.key = 'o'
    s.run_frames(10)
    assert 15 - only_ship(s)[1] >= 9

# ---- chapters 23 to 26: drawing it ourselves ----------------------------------
def lit(s, below=176):
    """Every set pixel of the screen, as (x, y). Rows from `below` down hold BASIC's report."""
    found = set()
    for y in range(below):
        address = 0x4000 + ((y & 0xC0) << 5) + ((y & 7) << 8) + ((y & 0x38) << 2)
        for column in range(32):
            byte = s.rd(address + column)
            if byte: found |= {(column * 8 + i, y) for i in range(8) if byte & (0x80 >> i)}
    return found

def picture(rows, width, x=0, y=0):
    return {(x + i, y + j) for j, row in enumerate(rows) for i in range(width) if row >> (width - 1 - i) & 1}

def byte_at(x, y, value): return picture([value], 8, x, y)

SHIP8_ROWS = list(SHIP)
SHIP16 = [(ART[i] << 8 | ART[8 + i]) for i in range(8)] + [(ART[16 + i] << 8 | ART[24 + i]) for i in range(8)]
FLAME_B = SHIP16[:14] + [0x0A50, 0x0420]

def narrowed(rows):
    """The banking frame: the left half of the ship drawn five eighths as wide."""
    out = []
    for row in rows:
        new = row & 0x00FF
        for x in range(8):
            if row >> (15 - x) & 1: new |= 1 << (15 - (8 - ((8 - x) * 5 + 4) // 8))
        out.append(new)
    return out

LEFT = narrowed(SHIP16)
RIGHT = [int(f'{row:016b}'[::-1], 2) for row in LEFT]
FRAMES = [SHIP16, FLAME_B, LEFT, RIGHT]
BULLET = [0x18, 0x3C, 0x3C, 0x18, 0x18, 0x18, 0x00, 0x24]
BOOM = [[0, 0, 0, 0, 0, 0x0180, 0x05A0, 0x03C0, 0x0FF0, 0x03C0, 0x05A0, 0x0180, 0, 0, 0, 0],
        [0, 0, 0x0100, 0x1108, 0x0990, 0x0520, 0x0240, 0x3C3C, 0x0240, 0x0520, 0x0990, 0x1108, 0x0080, 0, 0, 0],
        [0, 0x4102, 0, 0x0810, 0x2004, 0, 0, 0x4002, 0, 0, 0x2004, 0x0810, 0, 0x4082, 0, 0]]
ALIEN = [0, 0x0810, 0x0420, 0x0FF0, 0x1FF8, 0x3BDC, 0x399C, 0x7FFE, 0x6FF6, 0x6FF6, 0x2814, 0x2424, 0x0660, 0, 0, 0]

def checker(below=192): return {(x, y) for y in range(below) for x in range(256) if (x + y) % 2 == 0}

def outline(rows, width, x=0, y=0):
    """The pixels a mask cuts out: the picture and one pixel round it, inside its own box."""
    set_ = picture(rows, width)
    return {(x + i, y + j) for j in range(len(rows)) for i in range(width)
            if any((i + a, j + b) in set_ for a in (-1, 0, 1) for b in (-1, 0, 1))}

def masked(background, frame, x, y):
    return (background - outline(FRAMES[frame], 16, x, y)) | picture(FRAMES[frame], 16, x, y)

def position_of(found, rows=SHIP16, ys=None, xs=None):
    """Where the only thing on the screen is, if it is this picture."""
    assert found, 'nothing on the screen'
    offsets = picture(rows, 16)
    x = min(p[0] for p in found) - min(p[0] for p in offsets)
    y = min(p[1] for p in found) - min(p[1] for p in offsets)
    assert found == picture(rows, 16, x, y), f'something else is drawn near {x}, {y}'
    return x, y

def watch(s, frames, look):
    seen = []
    for _ in range(frames):
        s.run_frames(1); seen.append(look(s))
    return seen

@test
def g23_the_screen():
    assert lit(run_program('g23_byte')) == {(0, 0), (2, 0), (4, 0), (6, 0)}
    assert lit(run_program('g23_char_down')) == picture(SHIP8_ROWS, 8)
    assert lit(start('g23_next_line', frames=5), 192) == {(x, y) for x in (123, 124) for y in range(192)}
    assert lit(run_program('g23_scr_addr')) == picture(SHIP8_ROWS, 8, 120, 100)

@test
def g23_fill_shows_the_screen_order():
    s = start('g23_fill_slow', frames=100)
    rows = sorted({y for _, y in lit(s, 192)})
    assert rows[:3] == [0, 8, 16], rows
    s.run_frames(6100)
    assert len(lit(s, 192)) == 256 * 192

@test
def g23_scr_addr_is_right_everywhere():
    code, sym = sjasm('g23_scr_addr')
    s = Spectrum128(); m = s.m
    s.put(0x8000, code)
    for y in range(192):
        for x in (0, 7, 8, 100, 255):
            s.put(s.STACK, [RET_ADDR & 255, RET_ADDR >> 8]); m.sp = s.STACK; m.pc = sym['scr_addr']
            m.bc = y << 8 | x
            m.set_breakpoint(RET_ADDR); m.ticks_to_stop = 10_000
            while m.pc != RET_ADDR and m.ticks_to_stop: m.run()
            want = 0x4000 + ((y & 0xC0) << 5) + ((y & 7) << 8) + ((y & 0x38) << 2) + x // 8
            assert m.hl == want, (x, y, hex(m.hl), hex(want))

@test
def g24_our_sprites():
    assert lit(run_program('g24_sprite8')) == picture(SHIP8_ROWS, 8, 120, 100)
    assert lit(run_program('g24_sprite16')) == picture(SHIP16, 16, 120, 100)
    s = start('g24_compare')
    assert lit(s) == picture(SHIP8_ROWS, 8, 124, 83) | picture(SHIP8_ROWS, 8, 160, 84)

def time_between(name, first, last, *changes):
    """T-states from reaching label `first` to reaching label `last`."""
    src = open(f'{LIB}/{name}.asm').read()
    for old, new in changes:
        assert old in src, (name, old); src = src.replace(old, new, 1)
    _n[0] += 1
    code, sym = sjasm(f'time{_n[0]}', src)
    s = Spectrum128(); m = s.m
    s.run_frames(3, code)
    total = 0
    m.set_breakpoint(sym[first])
    for _ in range(20):
        m.ticks_to_stop = 200_000
        if m.run() & 8: m.on_handle_active_int()
        if m.pc == sym[first]: break
    assert m.pc == sym[first], first
    m.clear_breakpoint(sym[first]); m.set_breakpoint(sym[last])
    while m.pc != sym[last]:
        m.ticks_to_stop = 200_000
        if m.run() & 8: m.on_handle_active_int()
        total += 200_000 - m.ticks_to_stop
        assert total < 400_000, last
    return total

@test
def g24_compare_shows_how_much_faster_we_are():
    rom = time_between('g24_compare', 'plot_sprite', 'draw_sprite')
    ours = time_between('g24_compare', 'draw_sprite', 'again')
    assert rom > 20_000 and ours < 1_500, (rom, ours)

def heights(s, frames, extra=frozenset()):
    return watch(s, frames, lambda s: position_of(lit(s, 192) ^ set(extra))[1])

@test
def g24_moving():
    for name, stripe in (('g24_erase', set()), ('g24_xor', {(x, 64) for x in range(256)})):
        s = start(name)
        ys = heights(s, 400, stripe)
        assert min(ys) == 0 and max(ys) == 176, (name, min(ys), max(ys))
        assert all(abs(b - a) == 1 for a, b in zip(ys, ys[1:])), name
    # long enough between erasing and drawing for the television to pass the top of the picture
    assert time_between('g24_erase', 'erase_sprite', 'draw_sprite') > 20_000

@test
def g24_colour_clash():
    s = run_program('g24_colour')
    stripe = {(x, 96) for x in range(256) if not 120 <= x < 136}
    assert lit(s) == stripe | picture(SHIP16, 16, 120, 96)
    assert attrs(s, 12, 15, 2) == attrs(s, 13, 15, 2) == [0x45, 0x45]
    assert attrs(s, 12, 14, 1) == attrs(s, 12, 17, 1) == [0x46]

@test
def g25_shifting():
    square = lambda x, y: picture([0xFF] * 8, 8, x, y)
    assert lit(run_program('g25_shift_one')) == square(120, 64) | square(123, 72)
    assert lit(run_program('g25_shift_sprite')) == set().union(*[picture(SHIP8_ROWS, 8, 20 + 25 * k, 96) for k in range(8)])
    assert lit(run_program('g25_shift16')) == set().union(*[picture(SHIP16, 16, 10 + 27 * k, 88) for k in range(8)])
    assert lit(run_program('g25_preshift_make')) == set().union(*[picture(SHIP16, 16, 120 + k, 8 + 20 * k) for k in range(8)])

def places(s, frames): return watch(s, frames, lambda s: position_of(lit(s)))

@test
def g25_flies_a_pixel_at_a_time():
    for name in ('g25_preshift_draw', 'g25_zxe_sprite'):
        seen = places(start(name), 500)
        xs = [x for x, _ in seen]
        assert {y for _, y in seen} == {96} and min(xs) == 0 and max(xs) == 232, name
        assert all(abs(b - a) == 1 for a, b in zip(xs, xs[1:])), name

def over_background(changes=()):
    s = variant('g26_overwrite_problem', *changes)
    return lit(s)

@test
def g26_drawing_over_a_background():
    ship = picture(SHIP16, 16, 123, 88)
    box = {(x, y) for x in range(120, 144) for y in range(88, 104)}
    assert over_background() == (checker(176) - box) | ship
    assert lit(run_program('g26_or_problem')) == checker(176) | ship
    assert lit(run_program('g26_mask_sprite')) == masked(checker(176), 0, 123, 88)
    hole = outline(SHIP8_ROWS, 8, 120, 96)
    assert lit(run_program('g26_mask_one')) == (checker(176) - hole) | picture(SHIP8_ROWS, 8, 120, 96)

def which_frame(s, x, y):
    found = lit(s)
    for n in range(4):
        if found == picture(FRAMES[n], 16, x, y): return n
    raise AssertionError(f'no frame at {x}, {y}')

def run_lengths(values):
    out = [1]
    for a, b in zip(values, values[1:]):
        if a == b: out[-1] += 1
        else: out.append(1)
    return out

@test
def g26_animation():
    seen = watch(start('g26_anim_two'), 20, lambda s: which_frame(s, 123, 120))
    assert set(seen) == {0, 1} and set(run_lengths(seen)) == {1}, seen
    s = start('g26_anim_delay', frames=8)
    def look(s):
        found = lit(s)
        for n in (0, 1):
            x = min(p[0] for p in found)
            x0 = x - min(p[0] for p in picture(FRAMES[n], 16))
            if found == picture(FRAMES[n], 16, x0, 120): return n, x0
        raise AssertionError('no ship')
    seen = watch(s, 40, look)
    assert set(run_lengths([n for n, _ in seen])[1:-1]) == {6}
    assert all(b[1] - a[1] == 1 for a, b in zip(seen, seen[1:])), 'moves every frame'

def bank_frame(s):
    found = lit(s)
    for n in range(4):
        for x in range(0, 233, 2):
            if found == picture(FRAMES[n], 16, x, 150): return n, x
    raise AssertionError('no ship')

@test
def g26_banks_as_it_turns():
    for left, right in ((('o', 0), ('p', 0)), ((None, 2), (None, 1))):    # keys, then the joystick
        s = start('g26_anim_bank', frames=5)
        assert bank_frame(s)[0] in (0, 1) and bank_frame(s)[1] == 116
        for (key, stick_value), frame, direction in ((left, 2, -1), (right, 3, 1)):
            x = bank_frame(s)[1]
            s.key, s.kempston = key, stick_value
            s.run_frames(10)
            n, x2 = bank_frame(s)
            assert n == frame and (x2 - x) * direction >= 16, (frame, n, x, x2)
            s.key, s.kempston = None, 0
            s.run_frames(2)
            assert bank_frame(s)[0] in (0, 1), 'level again'
    for key, x in (('o', 0), ('p', 232)):
        s = start('g26_anim_bank', frames=5); s.key = key; s.run_frames(130)
        assert bank_frame(s)[1] == x

@test
def exported_sprite_files_hold_the_art():
    """The two editor files, read back independently of the programs."""
    for name, frames, has_mask, width in (('ship', [SHIP16], False, 16), ('fighter', FRAMES, True, 16),
                                          ('bullet', [BULLET], False, 8), ('alien', [ALIEN], True, 16),
                                          ('boom', BOOM, True, 16)):
        text = open(f'{LIB}/{name}_sprite.asm').read()
        for n, rows in enumerate(frames):
            for shift in range(8):
                block = text.split(f'{name}_frame{n}_shift{shift}:\n')[1].split('\n\n')[0]
                values = [[int(v, 16) for v in re.findall(r'\$([0-9a-f]{2})', line)] for line in block.splitlines()]
                if has_mask:
                    data = [v[1::2] for v in values]
                    mask = [[255 ^ b for b in v[0::2]] for v in values]
                    cut = set().union(*[byte_at(c * 8, y, b) for y, row in enumerate(mask) for c, b in enumerate(row)])
                    assert cut == outline(rows, width, shift, 0), (name, n, shift)
                else:
                    data = values
                got = set().union(*[byte_at(c * 8, y, b) for y, row in enumerate(data) for c, b in enumerate(row)])
                assert got == picture(rows, width, shift, 0), (name, n, shift)

@tries('g23_byte')
def _():
    assert lit(variant('g23_byte', ('LD (0x4000), A', 'LD (0x4001), A'))) == {(8, 0), (10, 0), (12, 0), (14, 0)}

@tries('g23_fill_slow')
def _():
    s = start('g23_fill_slow', ('    HALT                 ; one byte a frame, so we can watch\n',
                                '    LD A, L\n    AND 31\n    JR NZ, no_wait\n    HALT\nno_wait:\n'), frames=200)
    assert len(lit(s, 192)) == 256 * 192, 'a whole line each frame: done in under four seconds'

@tries('g23_char_down')
def _():
    assert lit(variant('g23_char_down', ('LD HL, 0x4000', 'LD HL, 0x400F'))) == picture(SHIP8_ROWS, 8, 120, 0)

@tries('g23_next_line')
def _():
    s = start('g23_next_line', ('LD (HL), 0x18', 'LD (HL), 0xFF'))
    assert lit(s, 192) == {(x, y) for x in range(120, 128) for y in range(192)}

@tries('g23_scr_addr')
def _():
    s = variant('g23_scr_addr', ('LD B, 100', 'LD B, 10'), ('LD C, 120', 'LD C, 200'))
    assert lit(s) == picture(SHIP8_ROWS, 8, 200, 10)

@tries('g24_sprite8')
def _():
    assert lit(variant('g24_sprite8', ('LD B, 100', 'LD B, 101'))) == picture(SHIP8_ROWS, 8, 120, 101)

@tries('g24_sprite16')
def _():
    assert lit(variant('g24_sprite16', ('LD C, 120', 'LD C, 123'))) == picture(SHIP16, 16, 120, 100)

@tries('g24_compare')
def _():
    s = start('g24_compare', ('    CALL plot_sprite\n', ''))
    assert lit(s) == picture(SHIP8_ROWS, 8, 160, 84)

@tries('g24_erase')
def _():
    assert time_between('g24_erase', 'erase_sprite', 'draw_sprite', ('LD BC, 1000', 'LD BC, 1')) < 4_000

@tries('g24_xor')
def _():
    s = start('g24_xor', ('LD B, 32', 'LD B, 16'))
    heights(s, 200, {(x, 64) for x in range(128)})

@tries('g24_colour')
def _():
    s = variant('g24_colour', ('SHIP_Y EQU 96', 'SHIP_Y EQU 100'))
    assert picture(SHIP16, 16, 120, 100) <= lit(s)
    assert attrs(s, 13, 15, 2) == [0x45, 0x45] and attrs(s, 14, 15, 2) == [0x47, 0x47], 'the third row is missed'

@tries('g25_shift_one')
def _():
    s = variant('g25_shift_one', ('LD B, 3', 'LD B, 5'))
    assert picture([0xFF] * 8, 8, 125, 72) <= lit(s)

@tries('g25_shift_sprite')
def _():
    s = variant('g25_shift_sprite', ('LD B, 96', 'LD B, 40'))
    assert lit(s) == set().union(*[picture(SHIP8_ROWS, 8, 20 + 25 * k, 40) for k in range(8)])

@tries('g25_shift16')
def _():
    s = variant('g25_shift16', ('ADD A, 27', 'ADD A, 24'))
    assert lit(s) == set().union(*[picture(SHIP16, 16, 10 + 24 * k, 88) for k in range(8)])

@tries('g25_preshift_make')
def _():
    s = variant('g25_preshift_make', ('LD C, 120', 'LD C, 40'))
    assert lit(s) == set().union(*[picture(SHIP16, 16, 40 + k, 8 + 20 * k) for k in range(8)])

@tries('g25_preshift_draw')
def _():
    xs = [x for x, _ in places(start('g25_preshift_draw', ('dx:     DEFB 1', 'dx:     DEFB 2')), 300)]
    assert min(xs) == 0 and max(xs) == 232 and {abs(b - a) for a, b in zip(xs, xs[1:])} == {2}

@tries('g25_zxe_sprite')
def _():
    assert {y for _, y in places(start('g25_zxe_sprite', ('LD B, 96', 'LD B, 160')), 100)} == {160}

@tries('g26_overwrite_problem')
def _():
    box = {(x, y) for x in range(120, 144) for y in range(20, 36)}
    assert over_background([('LD B, 88', 'LD B, 20')]) == (checker(176) - box) | picture(SHIP16, 16, 123, 20)

@tries('g26_or_problem')
def _():
    s = variant('g26_or_problem', ('LD A, 0xAA', 'LD A, 0'), ('LD A, 0x55', 'LD A, 0'))
    assert lit(s) == picture(SHIP16, 16, 123, 88)

@tries('g26_mask_one')
def _():
    s = variant('g26_mask_one', ('    AND C                ; cut a hole\n', ''))
    assert lit(s) == checker(176) | picture(SHIP8_ROWS, 8, 120, 96)

@tries('g26_mask_sprite')
def _():
    assert lit(variant('g26_mask_sprite', ('XOR A ', 'LD A, 2 '))) == masked(checker(176), 2, 123, 88)

@tries('g26_anim_two')
def _():
    s = start('g26_anim_two', ('    HALT\n', '    HALT\n    HALT\n'))
    seen = watch(s, 20, lambda s: which_frame(s, 123, 120))
    assert set(run_lengths(seen)[1:-1]) == {2}, seen

@tries('g26_anim_delay')
def _():
    s = start('g26_anim_delay', ('LD (HL), 6 ', 'LD (HL), 25'), frames=30)
    def flame(s): return frozenset((x - min(p[0] for p in lit(s)), y) for x, y in lit(s))
    assert set(run_lengths(watch(s, 100, flame))[1:-1]) == {25}

@tries('g26_anim_bank')
def _():
    s = start('g26_anim_bank', ('SUB 2', 'SUB 4'), ('ADD A, 2', 'ADD A, 4'), frames=5)
    s.key = 'o'; s.run_frames(10)
    assert 116 - bank_frame(s)[1] >= 36
    s.run_frames(40); assert bank_frame(s)[1] == 0

# ---- chapter 27: two screens ------------------------------------------------------
def shown(s):
    """Every set pixel of the screen being displayed."""
    return screen_pixels(s.bank(s.screen_bank))

def screen_pixels(data):
    found = set()
    for y in range(192):
        address = ((y & 0xC0) << 5) + ((y & 7) << 8) + ((y & 0x38) << 2)
        for column in range(32):
            byte = data[address + column]
            if byte: found |= {(column * 8 + i, y) for i in range(8) if byte & (0x80 >> i)}
    return found

def square_at(x, y): return picture([0xFF] * 8, 8, x, y)

def watch_the_display(s, frames):
    """Run in small steps. Fails if the picture being displayed is ever written to: it may only change by
    showing the other screen. Returns the frame number of every such flip."""
    m, flips, before = s.m, [], (s.screen_bank, bytes(s.bank(s.screen_bank)[:6912]))
    for frame in range(frames):
        ticks = 0
        while ticks < s.TSTATES:
            m.ticks_to_stop = 100
            ev = m.run()
            ticks += 100 - m.ticks_to_stop if ev != 4 else 100
            now = (s.screen_bank, bytes(s.bank(s.screen_bank)[:6912]))
            if now[0] != before[0]: flips.append(frame)
            else: assert now[1] == before[1], f'the screen on display was drawn on, in frame {frame}'
            before = now
        m.on_handle_active_int()
    return flips

@test
def g27_banks_hold_different_things():
    s = run_program('g27_page_bank')
    assert s.text(range(1)) == ['AB'] and s.paged == 0, s.text()
    assert s.bank(0)[0] == ord('A') and s.bank(1)[0] == ord('B')

@test
def g27_second_screen_appears():
    s = start('g27_show_shadow', frames=30)
    assert s.screen_bank == 5 and s.text(range(1)) == ['THE FIRST SCREEN']
    assert shown(s) != square_at(120, 96)
    s.run_frames(120)
    assert s.screen_bank == 7 and shown(s) == square_at(120, 96)

@test
def g27_flipping():
    s = start('g27_flip', frames=10)
    seen = watch(s, 200, lambda s: (s.screen_bank, frozenset(shown(s))))
    assert set(seen) == {(5, frozenset(square_at(32, 96))), (7, frozenset(square_at(216, 96)))}
    assert set(run_lengths(seen)[1:-1]) == {50}, run_lengths(seen)

def ships(*places): return set().union(*[picture(SHIP16, 16, x, y) for x, y in places])

@test
def g27_draws_on_the_hidden_screen():
    s = start('g27_draw_hidden', frames=2)
    assert len(watch_the_display(s, 215)) == 8
    assert s.screen_bank == 5 and shown(s) == ships(*((8 + 30 * k, 88) for k in (1, 3, 5, 7)))
    assert screen_pixels(s.bank(7)) == ships(*((8 + 30 * k, 88) for k in (0, 2, 4, 6)))

@test
def g27_trail_and_no_trail():
    s = start('g27_erase_trail', frames=150)
    assert shown(s) > ships((120, 176)) and len(shown(s) - ships((120, 176))) > 100, 'no trail'
    s = start('g27_erase_two', frames=2)
    watch_the_display(s, 60)
    assert shown(s) == ships((120, 176))
    assert screen_pixels(s.bank(5 if s.screen_bank == 7 else 7)) == ships((120, 172))

XS = [20, 180, 100, 60, 140, 220, 40, 200, 80, 160, 120, 10]
YS = [16, 64, 112, 160, 0, 32, 48, 80, 96, 128, 144, 176]

def fleet(step, count):
    """Where the ships of g27_main_loop are after `step` moves."""
    places = []
    for i, (x, y) in enumerate(zip(XS[:count], YS)):
        along = (x if i % 2 == 0 else 464 - x) + 2 * step
        places.append((along % 464 if along % 464 <= 232 else 464 - along % 464, y))
    return places

def check_fleet(name, count, frames, *changes):
    s = variant(name, *changes, frames=3)
    flips = watch_the_display(s, frames)
    picture_now = shown(s)
    steps = [n for n in range(1, 2 * frames) if picture_now == ships(*fleet(n, count))]
    assert steps, 'the screen does not show the ships and nothing else'
    return flips

@test
def g27_loop_never_shows_drawing():
    for name, count in (('g27_main_loop', 4), ('g27_budget', 6)):
        flips = check_fleet(name, count, 240)
        assert set(b - a for a, b in zip(flips, flips[1:])) == {1}, (name, flips[:10])
    s = start('g27_main_loop', frames=5)
    seen = watch(s, 120, lambda s: frozenset(shown(s)))
    assert all(x in [frozenset(ships(*fleet(n, 4))) for n in range(1, 140)] for x in seen)

@test
def g27_budget_times():
    mark = ('CALL draw_all\n', 'CALL draw_all\ndrawn:\n')
    for count, low, high in ((6, 40_000, 60_000), (12, 70_908, 110_000)):   # inside one frame, then over it
        more = ('SHIPS EQU 6', f'SHIPS EQU {count}')
        erase = time_between('g27_budget', 'erase_all', 'move_all', mark, more)
        draw = time_between('g27_budget', 'draw_all', 'drawn', mark, more)
        print(f'    {count} ships: erase {erase} T, draw {draw} T')
        assert low < erase + draw < high, (count, erase, draw)

@tries('g27_page_bank')
def _():
    s = variant('g27_page_bank', ('LD A, 1', 'LD A, 0'), ('LD A, 1', 'LD A, 0'))
    assert s.text(range(1)) == ['BB'], s.text()

@tries('g27_show_shadow')
def _():
    s = variant('g27_show_shadow', ('OR 8 ', 'OR 0 '), frames=150)
    assert s.screen_bank == 5 and s.text(range(1)) == ['THE FIRST SCREEN']

@tries('g27_flip')
def _():
    s = variant('g27_flip', ('LD B, 50', 'LD B, 5'), frames=10)
    assert set(run_lengths(watch(s, 60, lambda s: s.screen_bank))[1:-1]) == {5}

@tries('g27_draw_hidden')
def _():
    s = variant('g27_draw_hidden', ('CALL flip ', '; '), frames=250)
    assert s.screen_bank == 5 and not shown(s)

@tries('g27_erase_trail')
def _():
    with_erase = start('g27_erase_trail', frames=150)
    without = variant('g27_erase_trail', ('CALL erase_sprite', ''), frames=150)
    assert shown(without) > shown(with_erase) > ships((120, 176))

@tries('g27_erase_two')
def _():
    s = variant('g27_erase_two', ('INC HL', ''), frames=150)
    assert len(shown(s) - ships((120, 176))) > 100

@tries('g27_main_loop')
def _():
    for count in (6, 8):     # frame rates, with memory contention, are checked in tests/fuse/frame_rate.py
        check_fleet('g27_main_loop', count, 100, ('SHIPS EQU 4', f'SHIPS EQU {count}'))

@tries('g27_budget')
def _():
    flips = check_fleet('g27_budget', 12, 120, ('SHIPS EQU 6', 'SHIPS EQU 12'))
    assert set(b - a for a, b in zip(flips, flips[1:])) == {2}, flips[:10]

# ---- chapter 28: a starfield ------------------------------------------------------
TABLE = [(3, 20), (15, 200), (24, 96), (33, 150), (47, 7), (52, 240), (64, 121), (71, 61), (83, 180), (96, 33),
         (101, 222), (110, 88), (122, 140), (131, 12), (139, 252), (150, 75), (158, 196), (167, 108), (176, 44), (187, 163)]

def scattered(count, seed=0x5A3C):
    """What g28's scatter routine does: (y, x, speed) for each star."""
    def rnd():
        nonlocal seed
        seed = (seed * 5 + 1) & 0xFFFF
        return seed >> 8
    stars = []
    for i in range(count):
        x = rnd(); rnd(); y = rnd()
        stars.append((y - 64 if y >= 192 else y, x, ((count - i) & 1) + 1))
    return stars

def sky(stars, moves, speed=None):
    """The pixels of the stars after `moves` frames. Two on one spot cancel (XOR)."""
    found = set()
    for y, x, own in stars: found ^= {(x, (y + moves * (speed or own)) % 192)}
    return found

def falling(s, stars, speed=None, frames=260, background=None):
    """Each frame shows the stars one step further on than the last: returns the steps seen."""
    states = {frozenset(sky(stars, n, speed)): n for n in range(192)}
    seen = []
    for _ in range(frames):
        s.run_frames(1)
        picture_now = frozenset(lit(s, 192))
        assert picture_now in states, f'not a picture of the stars: {sorted(picture_now)[:6]}'
        seen.append(states[picture_now])
    assert all((b - a) % 192 == 1 for a, b in zip(seen, seen[1:])), seen[:12]
    return seen

@test
def g28_one_star_falls_and_returns():
    falling(start('g28_star_one', frames=5), [(0, 128, 1)])

@test
def g28_twenty_from_a_table():
    falling(start('g28_star_table', frames=5), [(y, x, 1) for y, x in TABLE])

@test
def g28_scattered_at_random():
    stars = scattered(20)
    assert len({y for y, _, _ in stars}) > 15 and len({x for _, x, _ in stars}) > 15, stars
    assert min(y for y, _, _ in stars) < 40 and max(y for y, _, _ in stars) > 150, 'spread down the screen'
    falling(start('g28_random', frames=5), stars, speed=1)

@test
def g28_two_speeds():
    stars = scattered(20)
    assert {v for _, _, v in stars} == {1, 2}
    falling(start('g28_parallax', frames=5), stars)

def comet_frames(s, stars, frames, x=116, y=150):
    """Each frame shows the whole game picture, one step further on. Returns (step, ship frame) for each."""
    skies = [sky(stars, n) for n in range(192)]
    states = {frozenset(masked(skies[n], f, x, y)): (n, f) for n in range(192) for f in (0, 1)}
    seen = []
    for _ in range(frames):
        s.run_frames(1)
        picture_now = frozenset(shown(s))
        assert picture_now in states, f'not the ship over the stars ({len(picture_now)} pixels)'
        seen.append(states[picture_now])
    assert all((b[0] - a[0]) % 192 == 1 for a, b in zip(seen, seen[1:])), seen[:12]
    return seen

@test
def comet_02_flies_over_the_stars():
    seen = comet_frames(start('comet_02', frames=8), scattered(20), 220)
    assert set(run_lengths([f for _, f in seen])[1:-1]) == {6}, 'the flame changes every 6 frames'
    s = start('comet_02', frames=8)
    flips = watch_the_display(s, 60)
    assert set(b - a for a, b in zip(flips, flips[1:])) == {1}

def ship_at(s, frame, x, y):
    found = shown(s)
    return picture(FRAMES[frame], 16, x, y) <= found and not (outline(FRAMES[frame], 16, x, y) - picture(FRAMES[frame], 16, x, y)) & found

@test
def comet_02_controls():
    for key, stick, frames, (dx, dy) in (('o', 2, (2,), (-2, 0)), ('p', 1, (3,), (2, 0)),
                                         ('q', 8, (0, 1), (0, -2)), ('a', 4, (0, 1), (0, 2))):
        for held, value in ((key, 0), (None, stick)):
            s = start('comet_02', frames=8)
            assert any(ship_at(s, f, 116, 150) for f in (0, 1))
            s.key, s.kempston = held, value
            s.run_frames(10)
            moved = [n for n in range(7, 12) if any(ship_at(s, f, 116 + n * dx, 150 + n * dy) for f in frames)]
            assert moved, ('2 pixels a frame', key, value)
    for key, frames, want in (('o', (2, 0, 1), (0, 150)), ('p', (3, 0, 1), (232, 150)),
                              ('q', (0, 1), (116, 0)), ('a', (0, 1), (116, 176))):
        s = start('comet_02', frames=8); s.key = key; s.run_frames(130)
        assert any(ship_at(s, f, *want) for f in frames), ('stops at the edge', key)

@tries('g28_star_one')
def _():
    s = variant('g28_star_one', ('    INC (HL)             ; one line down\n', '    INC (HL)\n    INC (HL)\n'), frames=5)
    ys = [next(iter(lit(s, 192)))[1] for _ in range(20) if not s.run_frames(1)]
    assert all(b - a == 2 for a, b in zip(ys, ys[1:])), ys

@tries('g28_star_table')
def _():
    falling(variant('g28_star_table', ('STARS EQU 20', 'STARS EQU 5'), frames=5), [(y, x, 1) for y, x in TABLE[:5]], frames=30)

@tries('g28_random')
def _():
    other = scattered(20, 0x1234)
    assert sky(other, 0) != sky(scattered(20), 0)
    falling(variant('g28_random', ('DEFW 0x5A3C', 'DEFW 0x1234'), frames=5), other, speed=1, frames=30)

@tries('g28_parallax')
def _():
    stars = [(y, x, ((20 - i) & 3) + 1) for i, (y, x, _) in enumerate(scattered(20))]
    s = variant('g28_parallax', ('AND 1\n', 'AND 3\n'), frames=5)
    states = [sky(stars, n) for n in range(192)]
    for _ in range(30):
        s.run_frames(1); assert lit(s, 192) in states

@tries('comet_02')
def _():
    s = variant('comet_02', ('STARS EQU 20', 'STARS EQU 40'), frames=8)
    flips = watch_the_display(s, 60)
    assert set(b - a for a, b in zip(flips, flips[1:])) == {1}, 'still 50 pictures a second'
    comet_frames(s, scattered(40), 30)

@test
def g28_redraws_about_as_fast_as_the_beam_arrives():
    """The figure chapter 28 quotes."""
    marks = (('    HALT\n', '    HALT\nafter:\n'), ('    JR loop', 'worked:\n    JR loop'))
    for name in ('g28_star_table', 'g28_random', 'g28_parallax'):
        t = time_between(name, 'after', 'worked', *marks)
        assert 13_500 < t < 15_500, (name, t)

# ---- chapter 29: bullets and aliens ------------------------------------------------
def play(name, *changes, frames=8):
    """Like start(), with the program's labels."""
    src = open(f'{LIB}/{name}.asm').read()
    for old, new in changes:
        assert old in src, (name, old); src = src.replace(old, new, 1)
    _n[0] += 1
    code, sym = sjasm(f'play{_n[0]}', src)
    s = Spectrum128(); s.run_frames(frames, code)
    return s, sym

def objects_of(s, sym, label, count=1):
    """(x, y) of each object in use in the table at `label`."""
    at = sym[label]
    return [(s.rd(at + 8 * i + 1), s.rd(at + 8 * i + 2)) for i in range(count) if s.rd(at + 8 * i)]

def scene(s, sym, tables):
    """What should be on screen for the objects now in memory."""
    found = set()
    for label, count, rows, width in sorted(tables, key=lambda t: t[0] == 'ship'):     # the ship is drawn last
        for x, y in objects_of(s, sym, label, count):
            if width == 16: found -= outline(rows, width, x, y)          # its mask clears a black edge
            found |= picture(rows, width, x, y)
    return found

def frames_of(s, sym, tables, frames, keys=None):
    """Run, checking that each frame shows exactly the objects as they stood a frame before (drawn hidden,
    then shown). Returns their positions frame by frame."""
    if keys is not None: s.key = keys
    before = scene(s, sym, tables); seen = []
    for _ in range(frames):
        s.run_frames(1)
        assert shown(s) == before, f'frame {len(seen)}: {len(shown(s) ^ before)} pixels wrong'
        before = scene(s, sym, tables)
        seen.append([objects_of(s, sym, t[0], t[1]) for t in tables])
    return seen

SHIP_T = ('ship', 1, SHIP16, 16)
def shot_t(label='shot', count=1): return (label, count, BULLET, 8)
def alien_t(label='alien', count=1): return (label, count, ALIEN, 16)

def settled(name, *changes):
    s, sym = play(name, *changes); s.run_frames(4)
    return s, sym

@test
def g29_one_bullet():
    s, sym = settled('g29_bullet_one'); t = [SHIP_T, shot_t()]
    assert shown(s) == picture(SHIP16, 16, 116, 160)
    frames_of(s, sym, t, 6, 'space')
    assert shown(s) == picture(SHIP16, 16, 116, 160) | picture(BULLET, 8, 120, 152)
    frames_of(s, sym, t, 20, 'o'); seen = frames_of(s, sym, t, 6, ['space', 'o'])
    assert seen[-1][1] == [(120, 152)] and seen[-1][0][0][0] < 100, 'the one bullet stays put'
    assert watch_the_display(s, 10)

@test
def g29_bullet_flies():
    s, sym = settled('g29_bullet_move'); t = [SHIP_T, shot_t()]
    ys = [f[1][0][1] for f in frames_of(s, sym, t, 3, 'space')[1:]]
    ys += [f[1][0][1] for f in frames_of(s, sym, t, 45, []) if f[1]]
    assert ys[-1] < 4 and all(a - b == 4 for a, b in zip(ys, ys[1:])), ys
    frames_of(s, sym, t, 6, [])
    assert shown(s) == picture(SHIP16, 16, 116, 160), 'gone at the top'
    assert frames_of(s, sym, t, 3, 'space')[-1][1], 'and can be fired again'

@test
def g29_many_bullets():
    s, sym = settled('g29_bullet_table'); t = [SHIP_T, shot_t('shots', 6)]
    seen = frames_of(s, sym, t, 100, 'space')
    counts = [len(f[1]) for f in seen]
    assert max(counts) == 6 and counts[:6] == sorted(counts[:6]), counts[:12]
    ys = sorted(y for _, y in seen[8][1])
    assert set(b - a for a, b in zip(ys, ys[1:])) == {4}, 'a solid stick of bullets'

def launches(seen):
    """The frames on which a new bullet appeared just above the ship."""
    return [i for i, f in enumerate(seen) if any(y == 152 for _, y in f[1])]

@test
def g29_fire_is_rationed():
    s, sym = settled('g29_fire_delay'); t = [SHIP_T, shot_t('shots', 6)]
    at = launches(frames_of(s, sym, t, 80, 'space'))
    assert set(b - a for a, b in zip(at, at[1:])) == {10}, at

def one_alien(s, sym, frames=200):
    return [f[0][0] for f in frames_of(s, sym, [alien_t()], frames)]

@test
def g29_alien_drifts():
    s, sym = settled('g29_enemy_one')
    seen = one_alien(s, sym)
    assert {x for x, _ in seen} == {120} and all((b - a) % 177 == 1 for (_, a), (_, b) in zip(seen, seen[1:]))

PLACES = [(24, 0), (72, 70), (120, 140), (168, 35), (216, 105)]
WAVE = [0, 5, 9, 12, 13, 12, 9, 5, 0, -5, -9, -12, -13, -12, -9, -5]

def swarm(name, *changes, count=5, frames=200):
    s, sym = play(name, *changes); s.run_frames(4)
    seen = [f[0] for f in frames_of(s, sym, [alien_t('aliens', count)], frames)]
    for a, b in zip(seen, seen[1:]):
        assert all((q[1] - p[1]) % 177 == 1 for p, q in zip(a, b)), (a, b)
    return s, seen

@test
def g29_five_aliens():
    s, seen = swarm('g29_enemy_table')
    assert [x for x, _ in seen[0]] == [x for x, _ in PLACES] and len(seen[-1]) == 5
    flips = watch_the_display(s, 40)
    assert set(b - a for a, b in zip(flips, flips[1:])) == {1}

@test
def g29_aliens_zigzag():
    _, seen = swarm('g29_enemy_zigzag')
    for frame in seen:
        assert [x for x, _ in frame] == [(base + WAVE[(y >> 1) & 15]) for (base, _), (_, y) in zip(PLACES, frame)], frame

@test
def g29_alien_homes_in():
    s, sym = settled('g29_enemy_home'); t = [SHIP_T, alien_t()]
    seen = frames_of(s, sym, t, 130)
    xs = [f[1][0][0] for f in seen]
    assert all(b - a in (0, 1) for a, b in zip(xs, xs[1:])) and xs[-1] == 116 and xs[0] < 40, xs[:5]
    seen = frames_of(s, sym, t, 20, 'p')                  # dodge right, 2 pixels a frame
    assert seen[-1][0][0][0] - seen[-1][1][0][0] >= 18, 'the ship is faster'
    later = frames_of(s, sym, t, 60, [])
    assert later[-1][1][0][0] == later[-1][0][0][0], 'and it catches up'

@tries('g29_bullet_one')
def _():
    s, sym = settled('g29_bullet_one', ('SUB 8 ', 'SUB 24 ')); s.key = 'space'; s.run_frames(5)
    assert objects_of(s, sym, 'shot') == [(120, 136)]

@tries('g29_bullet_move')
def _():
    s, sym = settled('g29_bullet_move', ('SUB 4\n', 'SUB 8\n'))
    ys = [f[1][0][1] for f in frames_of(s, sym, [SHIP_T, shot_t()], 12, 'space')[1:]]
    assert all(a - b == 8 for a, b in zip(ys, ys[1:])), ys

@tries('g29_bullet_table')
def _():
    s, sym = settled('g29_bullet_table', ('BULLETS EQU 6', 'BULLETS EQU 3'))
    assert max(len(f[1]) for f in frames_of(s, sym, [SHIP_T, shot_t('shots', 3)], 90, 'space')) == 3

@tries('g29_fire_delay')
def _():
    s, sym = settled('g29_fire_delay', ('FIRE_DELAY EQU 10', 'FIRE_DELAY EQU 25'))
    at = launches(frames_of(s, sym, [SHIP_T, shot_t('shots', 6)], 90, 'space'))
    assert set(b - a for a, b in zip(at, at[1:])) == {25}, at

@tries('g29_enemy_one')
def _():
    s, sym = settled('g29_enemy_one', ('    INC (IX+2)\n', '    INC (IX+2)\n    INC (IX+2)\n'))
    ys = [y for _, y in one_alien(s, sym, 120)]
    assert all(b - a == 2 or b == 0 for a, b in zip(ys, ys[1:])) and 0 in ys, ys

@tries('g29_enemy_table')
def _():
    swarm('g29_enemy_table', ('ALIENS EQU 5', 'ALIENS EQU 2'), count=2, frames=60)

@tries('g29_enemy_zigzag')
def _():
    s, sym = play('g29_enemy_zigzag', ('    RRA                  ; a new step every two lines\n', '')); s.run_frames(4)
    for f in frames_of(s, sym, [alien_t('aliens', 5)], 60):
        assert [x for x, _ in f[0]] == [base + WAVE[y & 15] for (base, _), (_, y) in zip(PLACES, f[0])]

@tries('g29_enemy_home')
def _():
    s, sym = settled('g29_enemy_home', ('    CALL home\n', '\n'))
    assert {f[1][0] for f in frames_of(s, sym, [SHIP_T, alien_t()], 30)} == {(20, 0)}

@test
def g29_ship_stops_at_the_edges_and_can_fire_from_them():
    s, sym = settled('g29_bullet_move'); t = [SHIP_T, shot_t()]
    for keys, want in (('o', (0, 160)), ('p', (232, 160)), ('q', (232, 16)), ('a', (232, 176))):
        seen = frames_of(s, sym, t, 130, keys)             # also checks the picture on every frame
        assert seen[-1][0] == [want], (keys, seen[-1])
    frames_of(s, sym, t, 2, [])
    for keys in ('q', 'o'):
        frames_of(s, sym, t, 130, keys)
    assert objects_of(s, sym, 'ship') == [(0, 16)]
    assert frames_of(s, sym, t, 3, 'space')[-1][1][0][0] == 4, 'fired from the top left corner'
    frames_of(s, sym, t, 10, [])
    frames_of(s, sym, t, 130, 'p')
    assert frames_of(s, sym, t, 3, 'space')[-1][1][0][0] == 236, 'and from the right edge'

# ---- chapter 30: collisions ---------------------------------------------------------
def touch_test(name, near, *changes, alien=(120, 80), columns=(100, 104, 106, 108, 110, 112, 126, 130, 134, 136)):
    """Fly the ship up and down past the alien; the border must be red exactly when near(dx, dy) says."""
    s, sym = settled(name, *changes)
    ax, ay = alien
    def where(): return s.rd(sym['ship'] + 1), s.rd(sym['ship'] + 2)
    seen = set()
    def step(key):
        s.key = key; s.border.clear(); s.run_frames(1)
        x, y = where()
        want = 2 if near(x - ax, y - ay) else 0
        assert s.border and s.border[-1] == want, ((x, y), s.border[-1:], want)
        seen.add(want)
    for i, column in enumerate(columns):
        while where()[0] != column: step('o' if where()[0] > column else 'p')
        end, key = (40, 'q') if i % 2 == 0 else (120, 'a')
        while where()[1] != end: step(key)
    assert seen == {0, 2}

def point_in(dx, dy): return 0 <= dx + 8 < 16 and 0 <= dy + 8 < 16
def boxes(size): return lambda dx, dy: abs(dx) < size and abs(dy) < size

@test
def g30_point_in_box():
    touch_test('g30_hit_point', point_in)

@test
def g30_boxes_overlap():
    touch_test('g30_hit_box', boxes(16))

@test
def g30_smaller_boxes():
    touch_test('g30_hit_fair', boxes(10))

@test
def g30_touch_programs_draw_both():
    s, sym = settled('g30_hit_box')
    frames_of(s, sym, [SHIP_T, alien_t()], 70, 'q')

def state_scene(s, sym, stars=0):
    """What should be on screen, with explosions and, for comet_03, stars."""
    found = set()
    for i in range(stars):
        y, x = s.rd(sym['stars'] + 5 * i), s.rd(sym['stars'] + 5 * i + 1)
        found ^= {(x, y)}
    for i in range(6):
        at = sym['shots'] + 8 * i
        if s.rd(at): found |= picture(BULLET, 8, s.rd(at + 1), s.rd(at + 2))
    things = [(sym['aliens'] + 8 * i, ALIEN) for i in range(3 if stars else 5)] + [(sym['ship'], SHIP16)]
    for at, art in things:
        state = s.rd(at)
        if not state: continue
        if state == 2: art = BOOM[(12 - s.rd(at + 7)) >> 2 & 3]
        x, y = s.rd(at + 1), s.rd(at + 2)
        found = (found - outline(art, 16, x, y)) | picture(art, 16, x, y)
    return found

def battle(name, frames, drive, *changes, stars=0, check=True):
    """Run, choosing keys each frame with drive(frame, s, sym). Returns the (state, x, y) of the aliens, the
    shots and the ship frame by frame, having checked that the screen shows them."""
    s, sym = settled(name, *changes)
    count = 3 if stars else 5
    before = state_scene(s, sym, stars); seen = []
    for f in range(frames):
        s.key = drive(f, s, sym)
        s.run_frames(1)
        if check: assert shown(s) == before, f'frame {f}: {len(shown(s) ^ before)} pixels wrong'
        before = state_scene(s, sym, stars)
        row = lambda label, i: tuple(s.rd(sym[label] + 8 * i + k) for k in (0, 1, 2))
        seen.append(([row('aliens', i) for i in range(count)], [row('shots', i) for i in range(6)], row('ship', 0)))
    return s, sym, seen

def sweep():
    """Fire all the time, flying from side to side."""
    way = ['o']
    def drive(f, s, sym):
        x = s.rd(sym['ship'] + 1)
        if x <= 4: way[0] = 'p'
        if x >= 228: way[0] = 'o'
        return ['space', way[0]]
    return drive

def no_bullet_left_inside(seen):
    for aliens, shots, _ in seen:
        for state, bx, by in shots:
            for a, ax, ay in aliens:
                assert not (state and a == 1 and 0 <= bx + 4 - ax < 16 and 0 <= by + 4 - ay < 16), ((bx, by), (ax, ay))

@test
def g30_bullets_hit_aliens():
    _, _, seen = battle('g30_bullets_enemies', 900, sweep())
    no_bullet_left_inside(seen)
    alive = [sum(a[0] == 1 for a in f[0]) for f in seen]
    assert alive[0] == 5 and alive[-1] == 0 and all(b <= a for a, b in zip(alive, alive[1:])), alive[::100]

@test
def g30_aliens_explode():
    _, _, seen = battle('g30_explode', 900, sweep())
    no_bullet_left_inside(seen)
    for i in range(5):
        states = [f[0][i][0] for f in seen]
        assert states[0] == 1 and states[-1] == 0, (i, states[::100])
        assert states.count(2) == 12, ('12 frames of explosion', i, states.count(2))

def changes_of(seen, was, now):
    return sum(a[0] == was and b[0] == now for x, y in zip(seen, seen[1:]) for a, b in zip(x[0], y[0]))

@test
def comet_03_everything_at_once():
    s, sym, seen = battle('comet_03', 700, sweep(), stars=12)
    assert changes_of(seen, 1, 2) >= 5, 'aliens shot'
    assert changes_of(seen, 2, 0) >= 3 and changes_of(seen, 0, 1) >= 3, 'and they come back'
    s.key = 'space'
    flips = watch_the_display(s, 60)
    assert set(b - a for a, b in zip(flips, flips[1:])) == {1}, '50 pictures a second'

@test
def comet_03_the_ship_can_be_hit():
    _, _, seen = battle('comet_03', 1500, lambda *a: [], stars=12)
    ships = [f[2] for f in seen]
    hit = next(i for i, sh in enumerate(ships) if sh[0] == 2)
    assert [sh[0] for sh in ships[hit:hit + 13]] == [2] * 12 + [1], ships[hit:hit + 14]
    assert ships[hit + 12] == (1, 116, 160), 'a new ship at the start'

@tries('g30_hit_point')
def _():
    touch_test('g30_hit_point', point_in, ('DEFB 1, 120, 80', 'DEFB 1, 40, 80'), alien=(40, 80), columns=(30, 40, 60))

@tries('g30_hit_box')
def _():
    touch_test('g30_hit_box', boxes(4), ('HITBOX EQU 16', 'HITBOX EQU 4'), columns=(112, 116, 118, 120, 124, 130))

@tries('g30_hit_fair')
def _():
    touch_test('g30_hit_fair', boxes(6), ('HITBOX EQU 10', 'HITBOX EQU 6'), columns=(112, 114, 116, 120, 124, 126, 130))

@tries('g30_bullets_enemies')
def _():
    s, sym = settled('g30_bullets_enemies', ('    LD (IX+0), 0         ; the bullet is used up\n', ''))
    s.key = 'space'; passed = False
    for _ in range(80):
        s.run_frames(1)
        gone = s.rd(sym['aliens'] + 16) == 0
        passed |= gone and any(s.rd(sym['shots'] + 8 * i) and s.rd(sym['shots'] + 8 * i + 2) < 20 for i in range(6))
    assert passed, 'a bullet carries on past the alien it hit'

@tries('g30_explode')
def _():
    _, _, seen = battle('g30_explode', 300, sweep(), ('    JP tick_boom ', '    RET '), check=False)
    stuck = [i for i, a in enumerate(seen[-1][0]) if a[0] == 2]
    assert stuck and all(f[0][i][0] == 2 for i in stuck for f in seen[-20:])

@tries('comet_03')
def _():
    _, _, seen = battle('comet_03', 200, sweep(), ('FIRE_DELAY EQU 10', 'FIRE_DELAY EQU 20'), stars=12)
    assert max(sum(shot[0] for shot in f[1]) for f in seen) <= 2, 'at most two shots in the air'

# ---- chapter 31: sound on the AY chip ------------------------------------------
def writes(s): return [(r, v) for _, r, v in s.ay_log]
def values(s, register): return [v for r, v in writes(s) if r == register]
TONE_A = [(0, 252), (1, 0), (7, 0b00111110), (8, 15)]

@test
def g31_one_tone():
    for name in ('g31_ay_note', 'g31_ay_write'):
        assert writes(variant(name)) == TONE_A, (name, writes(variant(name)))

def silenced_after(s, frames, registers=(8,)):
    """The last writes are the volumes going to 0, `frames` frames after the sound began."""
    assert writes(s)[-len(registers):] == [(r, 0) for r in registers], writes(s)
    took = s.ay_log[-1][0] - s.ay_log[0][0]
    assert frames - 1 <= took <= frames + 1, took

@test
def g31_tone_stops():
    s = variant('g31_ay_off')
    assert writes(s) == TONE_A + [(8, 0)]
    silenced_after(s, 50)

SCALE = [424, 377, 336, 317, 283, 252, 224, 212]

@test
def g31_scale():
    s = variant('g31_ay_pitch')
    assert [lo + 256 * hi for lo, hi in zip(values(s, 0), values(s, 1))] == SCALE
    starts = [f for f, r, _ in s.ay_log if r == 0]
    assert all(11 <= b - a <= 13 for a, b in zip(starts, starts[1:])), starts
    silenced_after(s, 96)

@test
def g31_chord():
    s = variant('g31_ay_channels')
    assert [s.ay[2 * c] + 256 * s.ay[2 * c + 1] for c in range(3)] == [424, 336, 283]
    assert (7, 0b00111000) in writes(s) and values(s, 9) == [12, 0] and values(s, 10) == [12, 0]
    silenced_after(s, 100, (8, 9, 10))

@test
def g31_noise():
    s = variant('g31_ay_noise')
    assert writes(s) == [(6, 16), (7, 0b00110111), (8, 15), (8, 0)]
    silenced_after(s, 50)

def square_column(s):
    red = [c for c in range(32) if s.rd(0x5980 + c) == 0x10]
    assert len(red) <= 1
    return red[0] if red else None

def effect(name, *changes):
    """Press SPACE once. Returns the sound chip writes made in each frame after it."""
    s = variant(name, *changes, frames=20)
    assert not s.ay_log, 'silent until SPACE'
    frames, columns = [], []
    for f in range(60):
        s.key = 'space' if f == 0 else None
        done = len(s.ay_log)
        s.run_frames(1)
        frames.append(dict((r, v) for _, r, v in s.ay_log[done:]))
        columns.append(square_column(s))
    moves = [f for f, (a, b) in enumerate(zip(columns, columns[1:])) if a != b]
    assert all(b - a == 4 for a, b in zip(moves, moves[1:])) and len(moves) >= 14, ('the square never pauses', moves)
    return s, frames

@test
def g31_laser():
    s, frames = effect('g31_sfx_laser')
    steps = [f for f in frames if 8 in f]
    assert [f[8] for f in steps] == list(range(14, -1, -1)), 'one step a frame, fading'
    assert [f[0] for f in steps] == [255 - 16 * t for t in range(14, -1, -1)]
    assert not any(frames[20:]), 'then quiet'

@test
def g31_boom():
    s, frames = effect('g31_sfx_boom')
    steps = [f for f in frames if 8 in f]
    assert [f[8] for f in steps] == [t // 2 for t in range(29, -1, -1)]
    assert [f[6] for f in steps] == [31 - t for t in range(29, -1, -1)]
    assert steps[-1][8] == 0 and not any(frames[40:])

@tries('g31_ay_note')
def _():
    assert values(variant('g31_ay_note', ('LD A, 252', 'LD A, 126')), 0) == [126]

@tries('g31_ay_write')
def _():
    assert values(variant('g31_ay_write', ('LD E, 15', 'LD E, 8')), 8) == [8]

@tries('g31_ay_off')
def _():
    silenced_after(variant('g31_ay_off', ('LD B, 50', 'LD B, 150')), 150)

@tries('g31_ay_pitch')
def _():
    silenced_after(variant('g31_ay_pitch', ('LD B, 12', 'LD B, 6')), 48)

@tries('g31_ay_channels')
def _():
    s = variant('g31_ay_channels', ('DEFB 2, 80, 3, 1', 'DEFB 2, 100, 3, 1'))
    assert s.ay[2] + 256 * s.ay[3] == 356

@tries('g31_ay_noise')
def _():
    assert values(variant('g31_ay_noise', ('LD E, 16', 'LD E, 2')), 6) == [2]

@tries('g31_sfx_laser')
def _():
    _, frames = effect('g31_sfx_laser', ('    CPL ', '    NOP '))
    pitches = [f[0] for f in frames if 8 in f]
    assert pitches == [16 * t for t in range(14, -1, -1)], 'the number falls, so the pitch rises'

@tries('g31_sfx_boom')
def _():
    _, frames = effect('g31_sfx_boom', ('    CPL\n', ''))
    assert [f[6] for f in frames if 8 in f] == list(range(29, -1, -1))

# ---- chapter 32: music ---------------------------------------------------------
def period(note):
    """The chip's pitch number for a note such as A4, as the editor's table has it."""
    names = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B']
    semitones = (int(note[-1]) - 4) * 12 + names.index(note[:-1]) - 9
    return round(1773400 / (16 * 440 * 2 ** (semitones / 12)))

LINE = [period(n) for n in 'A4 C5 E5 C5 F4 A4 C5 A4 G4 B4 D5 B4 E5 D5 C5 B4'.split()]

def pitches(s, channel=0):
    """(frame, pitch) for each time the channel's pitch was set."""
    low, found = 0, []
    for f, r, v in s.ay_log:
        if r == 2 * channel: low = v
        if r == 2 * channel + 1: found.append((f, low + 256 * v))
    return found

def steps(found): return {b[0] - a[0] for a, b in zip(found, found[1:])}

@test
def g32_tune_from_a_table():
    s = variant('g32_tune_table')
    assert [p for _, p in pitches(s)] == LINE
    assert steps(pitches(s)) <= {11, 12, 13}
    assert writes(s)[-1] == (8, 0)

def square_moves(s, frames):
    seen = []
    for _ in range(frames):
        s.run_frames(1); seen.append(square_column(s))
    moves = [f for f, (a, b) in enumerate(zip(seen, seen[1:])) if a != b]
    assert moves and all(b - a == 4 for a, b in zip(moves, moves[1:])), moves

def tune_frame(*changes, length=12):
    s = variant('g32_tune_frame', *changes, frames=4)
    square_moves(s, 450)
    found = pitches(s)
    assert [p for _, p in found][:32] == (LINE * 3)[:32], 'round and round'
    assert steps(found) == {length}, steps(found)

@test
def g32_tune_one_frame_at_a_time():
    tune_frame()

ROW_FRAMES = 6
PART_A = {0: 'A4 . C5 . E5 . C5 . F4 . A4 . C5 . A4 . G4 . B4 . D5 . B4 . E5 . D5 . C5 . B4 .',
          1: 'A2 . A3 . A2 . A3 . F2 . F3 . F2 . F3 . G2 . G3 . G2 . G3 . E2 . E3 . E2 . G#2 .'}

def expected_notes(channel, patterns=2):
    cells = PART_A[channel].split()
    return [(32 * p + row, period(n)) for p in range(patterns) for row, n in enumerate(cells) if n != '.']

@test
def g32_library_plays_the_tune():
    s = variant('g32_zxe_play', frames=4)
    square_moves(s, 390)
    for channel in (0, 1):
        found = pitches(s, channel)[:32]
        start = found[0][0]
        assert [(round((f - start) / ROW_FRAMES), p) for f, p in found] == expected_notes(channel), channel
    assert 10 not in {r for r, v in writes(s) if v}, 'channel C is free'

def boom_run(name, press, *changes, frames=80):
    s = variant(name, *changes, frames=20)
    done, per_frame = len(s.ay_log), []
    for f in range(frames):
        s.key = 'space' if press and f == 0 else None
        s.run_frames(1)
        per_frame.append([(r, v) for _, r, v in s.ay_log[done:]]); done = len(s.ay_log)
    return per_frame

def last(frame, register):
    found = [v for r, v in frame if r == register]
    return found[-1] if found else None

def check_boom(name, channel=2, *changes):
    """The effect has the channel for 30 frames; the tune's other channels never notice; then it is given back."""
    quiet, loud = boom_run(name, False, *changes), boom_run(name, True, *changes)
    others = [c for c in range(3) if c != channel]
    registers = {r for c in others for r in (2 * c, 2 * c + 1, 8 + c)}
    for f, (a, b) in enumerate(zip(quiet, loud)):
        assert [w for w in a if w[0] in registers] == [w for w in b if w[0] in registers], ('the tune goes on', f)
    noise_bit = 8 << channel
    assert [last(f, 8 + channel) for f in loud[:29]] == [t // 2 for t in range(29, 0, -1)]
    assert [last(f, 6) for f in loud[1:29]] == [31 - t for t in range(28, 0, -1)]
    assert all(not last(f, 7) & noise_bit for f in loud[1:29]), 'noise on for the effect'
    assert [[w for w in f if w[0] == 8 + channel] for f in loud[34:]] == [[w for w in f if w[0] == 8 + channel] for f in quiet[34:]]
    return quiet, loud

@test
def g32_effect_borrows_a_channel():
    quiet, loud = check_boom('g32_music_sfx')
    assert all(last(f, 7) & 32 for f in loud[34:]), 'noise off again'

@test
def g32_drums_return_after_the_effect():
    quiet, loud = check_boom('g32_drums')
    assert any(not last(f, 7) & 32 and last(f, 10) for f in quiet), 'drums are noise on C'

@tries('g32_tune_table')
def _():
    s = variant('g32_tune_table', ('DEFW 252', 'DEFW 126'))
    assert pitches(s)[0][1] == 126

@tries('g32_tune_frame')
def _():
    s = variant('g32_tune_frame', ('DEFB 12', 'DEFB 40'), frames=4)
    s.run_frames(120)
    found = pitches(s)
    assert found[1][0] - found[0][0] == 40

@tries('g32_zxe_play')
def _():
    change = ('CALL music_tick      ; one frame of the tune', 'CALL music_tick\n    CALL music_tick')
    s = variant('g32_zxe_play', change, frames=4)
    s.run_frames(100)
    found = pitches(s)
    assert found[1][0] - found[0][0] == ROW_FRAMES, 'twice as fast'

@tries('g32_music_sfx')
def _():
    check_boom('g32_music_sfx', 0, ('CHANNEL EQU 2', 'CHANNEL EQU 0'))

@tries('g32_drums')
def _():
    s = variant('g32_drums', ('"beat_lib.asm"', '"theme_lib.asm"'), frames=4)
    s.run_frames(200)
    assert not any(v for r, v in writes(s) if r == 10), 'no drums'

def comet_04_run(frames, drive, *changes):
    """Play, checking the picture as for comet_03 and collecting the sound chip writes of each frame."""
    log = []
    def recording(f, s, sym):
        log.append([(r, v) for _, r, v in s.ay_log]); s.ay_log.clear()
        return drive(f, s, sym)
    s, sym, seen = battle('comet_04', frames, recording, *changes, stars=12)
    return s, sym, seen, log[1:]

@test
def comet_04_with_music_and_effects():
    s, sym, seen, log = comet_04_run(700, sweep())
    melody = [f for f in log if any(r == 1 for r, v in f)]
    assert len(melody) > 40, 'the tune plays'
    assert changes_of(seen, 1, 2) >= 3, 'aliens shot'
    assert any((6, 31 - 29) in f for f in log), 'an explosion starts'
    assert any((5, 0) in f for f in log), 'a laser plays'

@test
def comet_04_fire_and_explosions_share_the_channel():
    s, sym, seen, log = comet_04_run(1200, lambda f, s, sym: ['space'] if f < 3 else [])
    lasers = [last(f, 4) for f in log[:20] if last(f, 4) is not None and (5, 0) in f]
    # that first bullet hits an alien a few frames later, and the explosion takes the laser's place
    assert len(lasers) >= 5 and lasers == [255 - 16 * t for t in range(11, 0, -1)][:len(lasers)], lasers
    assert any((6, 2) in f for f in log[:20]), 'an explosion cuts the laser short'
    hit = next(i for i, (a, x, ship) in enumerate(seen) if ship[0] == 2)
    assert [last(f, 6) for f in log[hit + 2:hit + 25]] == [31 - t for t in range(27, 4, -1)], 'the ship explodes, loudly'

@tries('comet_04')
def _():
    _, _, seen, log = comet_04_run(300, sweep(), ('"masked_fast.asm"', '"masked.asm"'))
    assert changes_of(seen, 1, 2) >= 1, 'the same game, drawn by the older routine'

# ---- chapter 33: score, lives and screens --------------------------------------
CHR = open(f'{LIB}/comet.chr', 'rb').read()
TITLE = open(f'{LIB}/title.scr', 'rb').read()

def words(s, row, column, length, screen=None):
    """Text drawn with comet.chr on the screen being shown."""
    data = s.bank(screen or s.screen_bank)
    glyphs = {CHR[8 * i:8 * i + 8]: chr(32 + i) for i in range(95, -1, -1)}
    out = ''
    for c in range(column, column + length):
        at = ((row & 0x18) << 8) + ((row & 7) << 5) + c
        out += glyphs.get(bytes(data[at + (l << 8)] for l in range(8)), '?')
    return out

def stored(s, sym, label, length=6): return bytes(s.rd(sym[label] + i) for i in range(length)).decode()

def on_title(s): return s.bank(s.screen_bank)[:6912] == TITLE

@test
def comet_font_and_title_are_whole():
    assert len(CHR) == 768 and len(TITLE) == 6912

@test
def g33_score_printed_by_the_rom():
    assert variant('g33_score_rom').text()[0] == '1250'

@test
def g33_score_as_digits():
    assert variant('g33_score_digits').text()[0] == '001750'

@test
def g33_own_font():
    s = variant('g33_font', frames=8)
    assert words(s, 10, 11, 9) == 'COMET RUN' and words(s, 13, 11, 10) == '0123456789'

def panel_is(s, score, lives):
    assert words(s, 1, 25, 5) == 'SCORE' and words(s, 5, 25, 5) == 'LIVES'
    assert words(s, 2, 25, 6) == score and words(s, 6, 25, 1) == lives, (words(s, 2, 25, 6), words(s, 6, 25, 1))
    assert all(words(s, row, 24, 1) == '|' for row in range(24))

@test
def g33_the_panel():
    s, sym = play('g33_panel')
    panel_is(s, '000000', '3')
    assert s.bank(5)[6144 + 24] == 0x46 and s.bank(7)[6144 + 31] == 0x46 and s.bank(5)[6144] == 0x47
    for key, axis in (('p', 0), ('q', 1), ('o', 0), ('a', 1)):
        s.key = key; s.run_frames(100)
    s.key = 'p'; s.run_frames(120)
    assert s.rd(sym['ship'] + 1) == 174, 'the ship stops short of the panel'
    s.key = None; s.run_frames(4)
    panel_is(s, '000000', '3')

def play_edited(name, included, *changes):
    """Like play(), for an edit the reader makes in a file the program includes."""
    text = open(f'{LIB}/{included}.asm').read()
    for old, new in changes:
        assert old in text, (included, old); text = text.replace(old, new, 1)
    return play(name, (f'    INCLUDE "{included}.asm"\n', text))

def lives_run(s, sym, frames):
    """(lives, score, safe) frame by frame."""
    seen = []
    for _ in range(frames):
        s.run_frames(1)
        seen.append((s.rd(sym['lives']), int(stored(s, sym, 'score')), s.rd(sym['safe'])))
    return seen

def check_lives(*changes, safetime=100, frames=2000):
    s, sym = play_edited('g33_lives', 'game', *changes)
    seen = lives_run(s, sym, frames)
    lost = [i for i in range(1, len(seen)) if seen[i][0] < seen[i - 1][0]]
    assert [seen[i][0] for i in lost] == [2, 1, 0], seen[-1]
    assert all(seen[i][2] == safetime for i in lost) and all(b - a > safetime for a, b in zip(lost, lost[1:]))
    assert words(s, 11, 7, 9) == 'GAME OVER'
    final = seen[-1]
    panel_is(s, f'{final[1]:06d}', '0')
    assert final[1] >= 500 and final[1] % 100 == 0, final
    return s, sym, lost

@test
def g33_three_lives():
    check_lives()

@test
def g33_the_ship_flashes_while_safe():
    s, sym = play('g33_lives')
    while s.rd(sym['lives']) == 3: s.run_frames(1)
    there = []
    for _ in range(40):
        s.run_frames(1)
        x, y = s.rd(sym['ship'] + 1), s.rd(sym['ship'] + 2)
        there.append(len(shown(s) & picture(SHIP16, 16, x, y)) > 60)
    assert 12 <= sum(there) <= 28 and True in there and False in there, there

@test
def g33_title_picture():
    s = variant('g33_title', frames=4)
    assert bytes(s.rd(0x4000 + i) for i in range(6912)) == TITLE

def waits_for_a_new_press(*changes):
    s = Spectrum128()
    src = open(f'{LIB}/g33_wait_fire.asm').read()
    for a, b in changes: src = src.replace(a, b, 1)
    _n[0] += 1
    code, _ = sjasm(f'wf{_n[0]}', src)
    def title(): return bytes(s.rd(0x4000 + i) for i in range(6144)) == TITLE[:6144]
    s.key = 'space'; s.run_frames(10, code)
    held = title()
    s.key = None; s.run_frames(5); released = title()
    s.key = 'space'; s.run_frames(5)
    return held, released, title()

@test
def g33_fire_must_be_released_first():
    assert waits_for_a_new_press() == (True, True, False)

def press_fire(s):
    s.key = None; s.run_frames(4); s.key = 'space'; s.run_frames(3); s.key = None; s.run_frames(6)

def one_game(s, sym):
    assert on_title(s), 'waiting on the title'
    press_fire(s)
    assert not on_title(s) and s.rd(sym['lives']) == 3 and stored(s, sym, 'score') == '000000'
    for _ in range(3000):
        s.run_frames(1)
        if s.rd(sym['lives']) == 0: break
    score = stored(s, sym, 'score')
    s.run_frames(20)
    assert words(s, 11, 7, 9) == 'GAME OVER'
    s.run_frames(200)
    assert on_title(s), 'back to the title'
    return score

@test
def g33_title_play_game_over_and_round_again():
    s, sym = play('g33_states')
    assert one_game(s, sym) == one_game(s, sym), 'the second game starts afresh'

@test
def g33_best_score_is_kept():
    s, sym = play('g33_hiscore')
    first = one_game(s, sym)
    assert stored(s, sym, 'best') == first and int(first) > 0
    press_fire(s)
    assert words(s, 9, 25, 4) == 'BEST' and words(s, 10, 25, 6) == first and stored(s, sym, 'score') == '000000'
    s.run_frames(30)
    assert words(s, 10, 25, 6) == first, 'on both screens'

@tries('g33_score_rom')
def _():
    assert variant('g33_score_rom', ('DEFW 1250', 'DEFW 9999')).text()[0] == '9999'

@tries('g33_score_digits')
def _():
    assert variant('g33_score_digits', ('LD B, 7 ', 'LD B, 9 ')).text()[0] == '002250'

@tries('g33_font')
def _():
    s = variant('g33_font', ('"COMET RUN"', '"HELLO ZX!"'), frames=8)
    assert words(s, 10, 11, 9) == 'HELLO ZX!'

@tries('g33_panel')
def _():
    s, sym = play_edited('g33_panel', 'panel', ('LD (HL), 0x46', 'LD (HL), 0x45'))
    assert s.bank(5)[6144 + 24] == 0x45 == s.bank(7)[6144 + 24]

@tries('g33_lives')
def _():
    check_lives(('SAFETIME  EQU 100', 'SAFETIME  EQU 250'), safetime=250, frames=3000)

@tries('g33_title')
def _():
    s = variant('g33_title', ('LD BC, 6912', 'LD BC, 6144'), frames=4)
    assert bytes(s.rd(0x4000 + i) for i in range(6144)) == TITLE[:6144]
    assert bytes(s.rd(0x5800 + i) for i in range(768)) != TITLE[6144:], 'no colours'

@tries('g33_wait_fire')
def _():
    held, _, _ = waits_for_a_new_press(('    JR NZ, release\n', ''))
    assert held is False, 'fire held from before goes straight past the title'

@tries('g33_states')
def _():
    s, sym = play('g33_states', ('LD B, 150', 'LD B, 50'))
    press_fire(s)
    while s.rd(sym['lives']): s.run_frames(1)
    s.run_frames(80)
    assert on_title(s)

@tries('g33_hiscore')
def _():
    s, sym = play('g33_hiscore', ('best:      DEFM "000000"', 'best:      DEFM "005000"'))
    one_game(s, sym)
    assert stored(s, sym, 'best') == '005000'

# ---- chapter 34: waves, and the whole game -------------------------------------
def enemies(s, sym, count):
    """(state, x, y, type) of each place in the enemy table."""
    return [tuple(s.rd(sym['aliens'] + 8 * i + k) for k in (0, 1, 2, 7)) for i in range(count)]

def swarm(name, count, frames, *changes, included=None, check=True):
    """Run, checking the picture, and list each arrival as (frame, place, x, type)."""
    s, sym = play_edited(name, included, *changes) if included else play(name, *changes)
    def picture_now():
        found = set()
        for state, x, y, _ in enemies(s, sym, count):
            if state: found = (found - outline(ALIEN, 16, x, y)) | picture(ALIEN, 16, x, y)
        return found
    before, table, arrivals, wrong = picture_now(), enemies(s, sym, count), [], []
    for f in range(frames):
        s.run_frames(1)
        if check and shown(s) != before: wrong.append(f)
        before, now = picture_now(), enemies(s, sym, count)
        for i, (a, b) in enumerate(zip(table, now)):
            if b[0] and (not a[0] or b[2] < a[2]): arrivals.append((f, i, b[1], b[3]))
        table = now
    assert not wrong, (len(wrong), wrong[:5])
    return s, sym, arrivals

def gaps(arrivals): return [b[0] - a[0] for a, b in zip(arrivals, arrivals[1:])]

@test
def g34_an_enemy_every_so_often():
    _, _, arrivals = swarm('g34_wave_timer', 4, 600)
    assert set(gaps(arrivals)) == {50} and all(32 <= x < 160 for _, _, x, _ in arrivals), arrivals
    assert len({x for _, _, x, _ in arrivals}) > 5

SCRIPT = [(32, 1), (64, 1), (121, 2), (81, 2)]     # a weaving one has taken its first step

@test
def g34_a_level_from_a_table():
    _, _, arrivals = swarm('g34_wave_script', 4, 800)
    assert [(x, kind) for _, _, x, kind in arrivals][:4] == SCRIPT, arrivals[:4]
    assert gaps(arrivals)[:3] == [25, 75, 25]

@test
def g34_enemies_weave():
    s, sym, _ = swarm('g34_wave_script', 4, 120)
    seen = []
    for _ in range(90):
        s.run_frames(1); seen += [x for state, x, _, kind in enemies(s, sym, 4) if state and kind == 2 and x > 100]
    assert max(seen) - min(seen) >= 25, (min(seen), max(seen))

@test
def g34_a_formation_from_one_entry():
    _, _, arrivals = swarm('g34_formation', 5, 400)
    first = [(x, kind) for f, _, x, kind in arrivals if f == arrivals[0][0]]
    assert first == [(40 + 32 * i, 1) for i in range(5)], first
    assert [(x, k) for _, _, x, k in arrivals][5:10] == [(41 + 32 * i, 2) for i in range(5)], arrivals[5:10]

def speeds_and_borders(name, frames, *changes, included=None):
    s, sym = play_edited(name, included, *changes) if included else play(name, *changes)
    seen, borders = [], set()
    for _ in range(frames):
        s.border.clear(); s.run_frames(1); borders |= set(s.border)
        v = s.rd(sym['speed'])
        if not seen or seen[-1] != v: seen.append(v)
    return seen, borders

@test
def g34_each_time_round_is_faster():
    assert speeds_and_borders('g34_harder', 2400) == ([1, 2, 3], {1, 2, 3})

@test
def g34_numbers_in_one_place():
    assert speeds_and_borders('g34_tuning', 2400) == ([1, 2, 3], {1, 2, 3})

def game_scene(s, sym):
    """The play area of comet_05."""
    found = set()
    for i in range(12):
        found ^= {(s.rd(sym['stars'] + 5 * i + 1), s.rd(sym['stars'] + 5 * i))}
    for i in range(6):
        at = sym['shots'] + 8 * i
        if s.rd(at): found |= picture(BULLET, 8, s.rd(at + 1), s.rd(at + 2))
    things = [(sym['aliens'] + 8 * i, ALIEN) for i in range(3)] + [(sym['ship'], SHIP16)]
    for at, art in things:
        state = s.rd(at)
        if not state or (art is SHIP16 and state == 1 and s.rd(sym['safe']) & 4): continue
        if state == 2: art = BOOM[(12 - s.rd(at + 7)) >> 2 & 3]
        x, y = s.rd(at + 1), s.rd(at + 2)
        found = (found - outline(art, 16, x, y)) | picture(art, 16, x, y)
    return found

def play_area(s): return {(x, y) for x, y in shown(s) if x < 192}

def comet_05(*changes, included='tuning'):
    s, sym = play_edited('comet_05', included, *changes) if changes else play('comet_05')
    s.run_frames(4)
    return s, sym

def game(s, sym, drive, frames=6000):
    """From the title, play one game with keys chosen by drive(), checking the play area and the sounds."""
    assert on_title(s), 'waiting on the title'
    press_fire(s)
    s.run_frames(3); s.ay_log.clear()
    seen, wrong, before = [], [], game_scene(s, sym)
    for f in range(frames):
        s.key = drive(f, s, sym)
        s.run_frames(1)
        if s.rd(sym['ship']) == 0: break
        if play_area(s) != before: wrong.append(f)
        before = game_scene(s, sym)
        row = lambda i: tuple(s.rd(sym['aliens'] + 8 * i + k) for k in (0, 1, 2))
        seen.append((s.rd(sym['lives']), int(stored(s, sym, 'score')), [row(i) for i in range(3)],
                     s.rd(sym['ship']), s.rd(sym['ship'] + 1)))
    s.key = None
    assert not wrong, (len(wrong), wrong[:5])
    assert seen[-1][0] == 0, ('the game ends', seen[-1])
    return seen

def check_end(s, sym, seen):
    s.run_frames(30)
    score = stored(s, sym, 'score')
    assert words(s, 11, 7, 9) == 'GAME OVER'
    assert words(s, 2, 25, 6) == score and words(s, 6, 25, 1) == '0', (words(s, 2, 25, 6), score)
    assert s.ay[8] == s.ay[9] == s.ay[10] == 0, 'silence'
    s.run_frames(200)
    assert on_title(s), 'back to the title'
    return score

def kills(seen):
    return sum(a[0] == 1 and b[0] == 2 for x, y in zip(seen, seen[1:]) for a, b in zip(x[2], y[2]))

@test
def comet_05_a_whole_game_without_touching_the_keys():
    s, sym = comet_05()
    seen = game(s, sym, lambda *a: None)
    lost = [i for i in range(1, len(seen)) if seen[i][0] < seen[i - 1][0]]
    assert [seen[i][0] for i in lost] == [2, 1, 0] and all(b - a > 100 for a, b in zip(lost, lost[1:])), lost
    assert seen[-1][1] == 50 * kills(seen), 'only the aliens that ran into us score'
    check_end(s, sym, seen)

@test
def comet_05_shooting_scores_and_the_best_is_kept():
    s, sym = comet_05()
    way = sweep()
    def drive(f, s, sym):
        x = s.rd(sym['ship'] + 1)
        if f >= 1500:                                      # then give up, in the thick of it
            return 'p' if x < 84 else 'o' if x > 84 else None
        return ['space', 'o'] if x >= 170 else way(f, s, sym)
    seen = game(s, sym, drive)
    assert kills(seen) >= 5 and seen[-1][1] == 50 * kills(seen), (kills(seen), seen[-1][1])
    assert max(x for *_, x in seen) <= 174, 'the ship keeps out of the panel'
    assert any(r == 0 for _, r, _ in s.ay_log) and any(r == 6 for _, r, _ in s.ay_log), 'music and explosions'
    score = check_end(s, sym, seen)
    assert stored(s, sym, 'best') == score
    press_fire(s)
    assert words(s, 10, 25, 6) == score and stored(s, sym, 'score') == '000000' and s.rd(sym['lives']) == 3
    s.run_frames(30)
    assert words(s, 10, 25, 6) == score, 'on both screens'

@test
def comet_05_enemies_fall_one_line_in_two_frames():
    s, sym = comet_05()
    press_fire(s)
    for _ in range(100): s.run_frames(1)
    heights = []
    for _ in range(40):
        s.run_frames(1); heights.append(s.rd(sym['aliens'] + 2))
    assert heights[-1] - heights[0] in (19, 20), heights
    assert set(b - a for a, b in zip(heights, heights[1:])) == {0, 1}, heights

@test
def comet_05_keys_and_joystick_steer_and_fire():
    for key, stick, dx, dy in (('o', 0, -1, 0), ('p', 0, 1, 0), ('q', 0, 0, -1), ('a', 0, 0, 1),
                               (None, 2, -1, 0), (None, 1, 1, 0), (None, 8, 0, -1), (None, 4, 0, 1)):
        s, sym = comet_05()
        press_fire(s); s.run_frames(2)
        at = lambda: (s.rd(sym['ship'] + 1), s.rd(sym['ship'] + 2))
        x, y = at()
        s.key, s.kempston = key, stick; s.run_frames(4); s.key, s.kempston = None, 0
        moved = (at()[0] - x, at()[1] - y)
        assert [(v > 0) - (v < 0) for v in moved] == [dx, dy], (key, stick, moved)
    for key, stick in (('space', 0), (None, 16)):
        s, sym = comet_05()
        press_fire(s); s.run_frames(20)
        assert not any(s.rd(sym['shots'] + 8 * i) for i in range(6))
        s.key, s.kempston = key, stick; s.run_frames(3)
        assert any(s.rd(sym['shots'] + 8 * i) for i in range(6)), (key, stick)

@tries('g34_wave_timer')
def _():
    _, _, arrivals = swarm('g34_wave_timer', 4, 300, ('WAVEGAP EQU 50', 'WAVEGAP EQU 80'))
    assert set(gaps(arrivals)) == {80}

@tries('g34_wave_script')
def _():
    _, _, arrivals = swarm('g34_wave_script', 4, 200, ('DEFB 25, 1, 64', 'DEFB 25, 1, 150'))
    assert arrivals[1][2] == 150

@tries('g34_formation')
def _():
    _, _, arrivals = swarm('g34_formation', 5, 200, ('FORMATION  EQU 5', 'FORMATION  EQU 3'))
    assert len([a for a in arrivals if a[0] == arrivals[0][0]]) == 3

@tries('g34_harder')
def _():
    assert speeds_and_borders('g34_harder', 2400, ('TOPSPEED   EQU 3', 'TOPSPEED   EQU 2'))[0] == [1, 2]

@tries('g34_tuning')
def _():
    seen, _ = speeds_and_borders('g34_tuning', 1200, ('FIRSTSPEED  EQU 1', 'FIRSTSPEED  EQU 2'), included='tuning')
    assert seen == [2, 3]

@tries('comet_05')
def _():
    s, sym = comet_05(('START_LIVES EQU 3', 'START_LIVES EQU 5'))
    press_fire(s)
    assert s.rd(sym['lives']) == 5 and words(s, 6, 25, 1) == '5'

@test
def every_try_exercise_has_a_test():
    book = open(os.path.join(ROOT, 'z80_book.html')).read()
    section = book[book.index('<section id="chapter-17">'):book.index('<section id="conclusion-what-you-gain">')]
    with_try = [part.split('"')[0].replace('-', '_') for part in section.split('<h3 id="')[1:] if '<strong>Try:</strong>' in part]
    assert sorted(with_try) == sorted(TRIES), set(with_try) ^ set(TRIES)


# ---- the emulated 128K itself ---------------------------------------------------
def run128(src):
    _n[0] += 1
    code, _ = sjasm(f'm128_{_n[0]}', f'    ORG 0x8000\n{src}\n    RET\n')
    s = Spectrum128(); s.run(code); return s

PAGE = "    LD BC, 0x7FFD\n    LD A, {}\n    OUT (C), A\n"

@test
def machine128_keeps_each_bank_separate():
    src = ''.join(PAGE.format(0x10 | n) + f"    LD A, {n + 100}\n    LD (0xC000), A\n" for n in (0, 1, 3, 4, 6, 7))
    s = run128(src + PAGE.format(0x11) + "    LD A, (0xC000)\n    LD (0x9000), A\n" + PAGE.format(0x10))
    assert s.rd(0x9000) == 101
    assert [s.bank(n)[0] for n in (0, 1, 3, 4, 6, 7)] == [100, 101, 103, 104, 106, 107]

@test
def machine128_shows_the_second_screen():
    # copy the ROM font's "A" into the top left cell of bank 7
    src = PAGE.format(0x17) + "    LD HL, 0x3D00 + 33*8\n    LD DE, 0xC000\n    LD B, 8\nl:  LD A, (HL)\n    LD (DE), A\n    INC HL\n    INC D\n    DJNZ l\n"
    s = run128(src + PAGE.format(0x18))
    assert s.screen_bank == 7 and s.text() == ['A'] and s.text(screen=5) == []

@test
def machine128_records_ay_writes():
    s = run128("    LD BC, 0xFFFD\n    LD A, 8\n    OUT (C), A\n    LD B, 0xBF\n    LD A, 15\n    OUT (C), A\n"
               "    LD B, 0xFF\n    IN A, (C)\n    LD (0x9000), A")
    assert s.ay[8] == s.rd(0x9000) == 15
    assert [(r, v) for _, r, v in s.ay_log] == [(8, 15)]

@test
def machine128_reads_an_idle_joystick_as_zero():
    s = run128("    IN A, (31)\n    LD (0x9000), A")
    assert s.rd(0x9000) == 0

@test
def machine128_game_keys_read_as_pressed():
    for key, (row, bit) in KEYROWS.items():
        if key in ('1', 'caps'): continue
        code, _ = sjasm(f'key_{key}', f'    ORG 0x8000\n    LD BC, {row * 256 + 0xFE}\n    IN A, (C)\n    LD (0x9000), A\n    RET\n')
        for held, want in ((key, 0xFF & ~bit), (None, 0xFF)):
            s = Spectrum128(); s.key = held; s.run(code)
            assert s.rd(0x9000) == want, (key, held)

@test
def machine128_rejects_locking_the_paging():
    try:
        run128(PAGE.format(0x30) + PAGE.format(0x11) + "    HALT")
    except AssertionError as e:
        assert 'locked' in str(e), e
    else:
        raise AssertionError('a write after locking was not noticed')

PROBE_OUTPUT = ['ROM OK 1234', 'PAGE 16', 'SP OK', 'BANK OK', 'AY OK']

@test
def machine128_tape_program_uses_rom_banks_and_ay():
    """tests/g00_probe128.asm, through the BASIC loader.  Run it in Fuse too: see CLAUDE.md."""
    s = load_program('g00_probe128', folder=os.path.join(ROOT, 'tests'))
    assert s.screen_bank == 7 and s.paged == 0
    assert s.text(range(5)) == PROBE_OUTPUT, s.text()
    assert any(s.bank(5)[((20 & 0x18) << 8) + ((20 & 7) << 5) + 30 + (l << 8)] for l in range(8)), 'plotted dot'
    assert s.bank(7)[0x1800 + 21 * 32] == 0x10, 'red bar on the second screen'


if __name__ == '__main__':
    only = sys.argv[1:]
    bad = 0
    for name, ok, msg in RESULTS:
        if only and name not in only: continue
        print(('PASS ' if ok else 'FAIL ') + name + ('' if ok else '  -> ' + msg))
        bad += not ok
    print(f'\n{len(RESULTS) - bad}/{len(RESULTS)} passed')
    sys.exit(1 if bad else 0)
