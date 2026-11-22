---
description: Review the Z80 book for readability, example quality, concept ordering, relevance and duplication
argument-hint: "[chapter number, section id, or blank for the whole book]"
---

Review `z80_book.html` as an editor would, for a reader who is a competent
programmer in a high-level language (Python, JavaScript, C#) and knows nothing
about assembly, the Z80 or the ZX Spectrum. Scope: $ARGUMENTS (if blank, the
whole book, including both appendices).

**Report findings. Do not edit the book, `lib/` or `tests/` unless I ask you to.**

## How to work

1. **Measure before you judge.** Write throwaway scripts (in the scratchpad, not
   the repo) to get facts, then read the prose to interpret them. Do not rely on
   impressions or on memory of earlier reviews. Re-derive everything from the
   current file. Useful measurements:
   - Words per chapter, and the median and largest code listing per chapter.
   - For every instruction (mnemonic) and every key term, the first chapter it is
     *used* against the chapter that *explains* it (Appendix 2 lists the intended
     chapter; check it is still true).
   - Repeated passages: shared runs of 8-10 words in prose and shared runs of 3-4
     lines in code, across chapters.
   - Sentences over about 45 words.
   - Every `Chapter N` / `Appendix N` reference checked against the real chapter
     numbers; every `href="#..."` against the ids; duplicate ids; balanced tags.
2. **Run the code.** Extract every complete program (`ORG` ... `END`) from the book,
   assemble it with `pasmo`, run it on the emulated ROM (see `tests/test_lib.py`;
   use `.venv/bin/python`), and confirm it prints exactly what the text says. Run
   `.venv/bin/python tests/test_lib.py`. Check that each book listing matches its
   `lib/` file. A program that the book presents in several parts (such as the
   String Tools project) must be reassembled from its parts and compared with its
   `lib/` file line by line. Report anything that is not covered by a test.
3. **Read it as the reader would**, in order, one chapter at a time. At each point
   ask what the reader already knows. Quote the sentence or listing and give the
   chapter and section id for every finding.

## What to check

**Concept ordering**
- Is any instruction, flag, register, directive or term used before it has been
  introduced? A one-line gloss at point of use counts as introduced; a bare
  mention does not. Pay special attention to the flags (carry, zero, sign), the
  stack, pointers and addresses, signed numbers, ports, interrupts and
  hexadecimal.
- Do forward references name the right chapter, and are they needed at all? Prefer
  removing a forward reference to leaning on one.
- Does an example use a jump, loop or subroutine before the chapter that teaches
  it?

**Examples**
- Is each example the simplest one that makes its point? Flag listings that are
  long for where they sit in the book, that introduce several new ideas at once,
  or that need hardware or system knowledge (screen, ports, ROM addresses) the
  reader does not yet have. Say what a simpler example would be.
- Is each example relevant to what was just explained, or does it illustrate
  something else, or something later?
- Does the listing contain unexplained lines, undefined labels, or comments that
  repeat the code instead of explaining it?
- Are examples shown with their expected output, and is that output verified?
- Is there a comparison with high-level languages wherever the text says
  "compared with" or "difference"? Every comparison must name both sides.

**Duplication and flow**
- The same concept explained more than once. Say which explanation to keep.
  Distinguish deliberate reinforcement (a short reminder or a pointer such as "as
  in Chapter 8") from repeated teaching (a full second explanation).
- Material in the wrong place: text that belongs in another section or chapter,
  a note that does not follow from the paragraph above it, a listing separated
  from the text that introduces it, a summary note not at the end of its chapter.
- Does each chapter follow the same shape (high-level languages, Z80, examples,
  comparison note), and do the chapters build on one another?

**Readability**
- Sentences that are too long, paragraphs that carry several ideas, jargon without
  a gloss, vague words such as "simply" or "just" used where the step is not
  simple.
- Consistent conventions: binary (`%...`) where the bit pattern matters and hex
  only for addresses; `JR` for short jumps and `JP` only where needed; `OR A` for
  a zero test; one name for each concept; consistent capitalisation of mnemonics,
  registers and flags.
- Formatting: no whole paragraphs in bold, real lists rather than runs of
  paragraphs, tables that earn their place, headings that say what the section is
  about.
- Pacing: chapters of very different length, a chapter that is only a list, or a
  reference table that no example uses.

**Accuracy**
- Technical claims about the Z80 and the Spectrum, checked rather than assumed
  (flag behaviour, instruction effects, addresses, T-states, port behaviour).
- Claims in the text that the code does not demonstrate, and code that does not
  do what its comment says.
- Appendix 2 and the table of contents agree with the chapters.

## How to report

1. A short overall verdict (a few sentences).
2. Findings grouped under the headings above and **ranked by how much they hurt the
   reader**, most serious first. For each: where (chapter and section id), a short
   quote or the listing, what is wrong, and the specific fix you would make.
3. Things that are working well, briefly, so they are not changed by accident.
4. What you measured, what you ran, and what you could not check.
5. A suggested order for the fixes, and ask which to do.

Be specific and honest. Say so if a concern turns out to be fine, and do not pad
the report with minor wording preferences when there are structural problems.
