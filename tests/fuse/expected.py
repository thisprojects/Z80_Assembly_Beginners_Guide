"""Print what each lib/ program should show on screen, one line per program, using the
emulator in tests/test_lib.py.  Compare these lines with the Fuse screenshots.
Run from the repo root:  .venv/bin/python tests/fuse/expected.py"""
import os, sys
sys.argv = ['x', 'none']                       # stop test_lib.py running its own tests
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
import test_lib as T
LOADED = ('debug_bug', 'debug_bug_fixed', 'debug_bug_probe')   # need the BASIC loader
for n in T.PROGRAMS:
    try:
        if T.machine_for(n) is T.Spectrum128:      # many of these never return: show the screen after 3 s
            s = T.Spectrum128(); s.run_frames(150, T.pasmo_bin(n)); out = s.text()
        else:
            out = T.loaded_output(n) if n in LOADED else T.run_program(n).text()
    except Exception as e:
        out = [f'(waits for a key: {str(e)[:40]})']
    print(n, '|', ' / '.join(out)[:160])
