# Rules of this repository

This repository is a program in Rattle that says what the daemons of several machines are at, and the units that it is
made of. The rules by which a tree is measured are the same for all repositories that luci.rt keeps. Below them stands
what only this one asks for:

- `docs/model.md` comes first. It says what each set is, what can be said of it, what changes it, what never happens and
  what always happens at last. A change that makes one of its sentences false changes the sentence too, and its theorem.
- The units `machine`, `board` and `claim` are plain Rattle, without `#![dialect(Rust)]`: each function's contract says
  exactly what it gives, in the words of `units/NAME/specs`, and the theorems of the model stand there with their proofs.
  They read no file, no clock and no board. Whatever decides something belongs there. All other files are in the Rust
  dialect.
- Nothing grows without a bound: not a log, not a file, not a list that is kept.
- Nobody's name, address, work or key stands in this repository, not even in a test or an example.
- The whole program stays below 1,500 lines, blank ones and comments not counted. A change that adds something looks
  first for what can go.
