# rattle-ledger

A few machines, each with some daemons that do work, and one question: what are all of them at? Any one of these machines
can answer it.

Each machine writes only its own place on a board that all of them share, and reads all places. There is no order among the
machines, nobody who leads, no vote and no block. So one machine alone can go on while all others sleep, and a new one
asks nobody. The board is a private git repository, and what git gives is enough: a push that is taken only if nothing has
changed since the look. That one push also settles which machine does a work that several could do. It is the form of
Disk Paxos, with one disk.

`docs/model.md` (in Japanese) says what each part is, what changes it, what never happens and what always happens at last,
with short proofs. Three units are that model in Rattle, and their theorems have the same names there and here:

- `machine`: what a machine is at. Nobody sets that. It is the fold of the machine's transactions, and those are the
  differences between what was told last and what its daemons' program says now.
- `texts`: the JSON texts that the program reads and writes, turned into the types of `machine` and back.
- `board`: what a machine knows of all others, the clock that they have in common, who is silent, when a machine writes and
  when it reads, and how it sees that somebody else has its key.
- `claim`: who has a work, and when a work is free again.

They read no file, no clock and no board, so every program can use them. Every function is proved to give what its contract
says, every path is taken by a test, and every requirement in `spec/requirements.txt` has tests that show it. The
repository is kept by luci.rt, which measures all this before it accepts a change. `docs/rules.md` has the rules.

The program `ledger` does what the model says, with files, git and a page. `docs/formats.md` says what it reads and
writes, and `docs/running.md` how it is run on a machine.

The unit `page` serves one page of plain text at a port of its own machine, for whoever knows its key.

The unit `git` is the board: a git repository that machines share, and this machine's copy of it.

The unit `answer` turns what is known of all machines and the time into the one plain text that a person, or a program that reads as a person does, reads.

The unit `home` reads and writes the files of one machine's folder: its lock, settings, keys, own record, page key, size and what its program says now.

The unit `packet` writes and reads the packet: the two lines by which a machine says what it is at, and how the others know that it was this machine.
