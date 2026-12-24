# rattle-ledger

**This repository is at rest since 24 December 2026.** What is here was tried and works, and it stays, but nothing is added to it. The work goes on once several machines compete for the requests of one queue.

For whoever has a few machines at home or in the cloud, with programs on them that work by themselves: **ask any one of the machines, and it says what all of them are at.**

    1 of 2 machines are here, 1 of their 2 daemons are at work. Board read: 5 s ago.
    attic-4a03282d2f7f6494 says so at 2026-12-23T12:16:20Z.

    attic-4a03282d2f7f6494 is here, heard 0 s ago: builder 12
      1  shop 84, Let the cart keep its items for a week: measuring (this step began 20 s ago, this work 16 min ago)
      2  free (this began 20 s ago)
      What ended last, or waits for somebody:
        2026-12-23T12:16:00Z shop 85, Show the price with tax: waits for your vote
        2026-12-23T09:30:00Z shop 83, Sort the shelves by size: merged as version 83

    barn-4438fa1940e7d6e2 is silent since 2026-12-23T11:10:00Z, 1 h 6 min ago: it is off, asleep or cut off. When it was heard last: builder 11
      1  free (this began at 2026-12-23T10:50:00Z)
      2  blog 7, Sort the posts by date: writing (this step began at 2026-12-23T11:06:00Z, this work at 2026-12-23T10:50:00Z)
      What ended last, or waits for somebody:
        2026-12-23T09:11:00Z blog 6, Give each post an address of its own: merged as version 41

No server is needed, and no open port. The machines meet in a private git repository, such as one at GitHub: each writes only its own place there and reads all places. So they needn't reach each other, one alone can go on while all others sleep, and a new one asks nobody. While the repository is out of reach, each machine goes on and says of when its knowledge is. There is no leader, no vote and no block. It is the form of Disk Paxos, with one disk.

What your own program has to do for it is one small file, renewed once a minute: what each of its daemons is at.

## Get it

The program is one file for Linux on x86-64, and needs git. It is written in [Rattle](https://github.com/anthropics/rattle), and there is nothing to download yet. The README of [rattle-std](../../../rattle-std), the repository beside this one, says how to build the compiler. With that, this builds the program, here in this folder:

    sh build.sh PATH/rattle/rattle ledger

## Run it

    mkdir -m 700 HOME-OF-THE-LEDGER
    echo '{"board":"https://github.com/YOU/YOUR-BOARD.git"}' > HOME-OF-THE-LEDGER/settings.json
    ./ledger run HOME-OF-THE-LEDGER &
    curl -H "Authorization: Bearer $(cat HOME-OF-THE-LEDGER/page-key)" http://127.0.0.1:8471/

`docs/running.md` has the rest: the login, a service, the page for a phone, and what to do when something is missing. `docs/formats.md` says what the program reads and writes.

## Why to believe it

`docs/model.md` (in Japanese) says what each part is, what changes it, what never happens and what always happens at last, with short proofs. The units `machine`, `board` and `claim` are that model in Rattle, with the same theorems, checked by the compiler. They read no file, no clock and no board, so other programs can use them. The other units read files, git or the network, or put texts together. They have a test for every path but those that `spec/exclusions.txt` names, each with its reason. `docs/reference.md` lists what is required of each.

The repository is written and measured by luci.rt, a program that isn't public. Nothing here needs it.
