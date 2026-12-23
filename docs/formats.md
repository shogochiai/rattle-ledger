# Formats

What the program reads and writes. All of it is JSON in UTF-8, but for the answer, which is plain text. A time is a whole number of seconds since 1970 by the board's clock.

These rules hold for every text that is read:

- A name that isn't known is left out. What is missing is an empty text, 0, an empty list or `false`.
- A value of another kind than said here makes the whole text unreadable. So does a name that comes twice in one object, a list with more than 100 items, and a transaction of a kind that isn't known.
- What a program says in words is cut after 200 characters: `program`, `still`, `note`, `work`, `step`, `title` and `ended`.
- `form` is 1. A text with another `form` counts as unreadable, and the reason given is `this has form 2, and this program knows form 1`. A name in form 1 never gets another meaning; a new name can come without a new form.

What happens with an unreadable text is said for each one below. Only `settings.json` keeps the program from starting.

## `now`: what the daemons' program says

One file, `HOME/now`, written by the program whose daemons are told of, and by nobody else. It is the whole of what this program has to do:

    {"form":1,"program":"builder 12","still":"","daemons":[{"work":"shop 84","step":"measuring","title":"Let the cart keep its items for a week"},{"ended":"shop 85: refused"}]}

- `program`: what it is called, with its version.
- `still`: a sentence that says why nothing goes on with any daemon, or empty.
- `daemons`: all of them, always in the same order, since a daemon is its place in the list. One at work has `work` (what a person calls the work, not empty), `step` and `title`. One without `work` is free, and `ended` may say how its last work ended.

There are no times in it, and nothing about the machine: the ledger knows both itself.

It is replaced as a whole: written beside, then renamed. It is written at each change, once a second at most, and at least once a minute.

| the file | what is told of the machine |
| --- | --- |
| is there and new | what it says |
| wasn't written for 180 seconds | the same, and that it stands still: `its program gives no answer` |
| can't be read, or has another form | what was known before, and that it stands still: `the file of its program can't be read: ` and why |
| isn't there | that it stands by without a program, with no daemons |

## What a machine is at, and its transactions

Nobody writes down what a machine is at. It is the fold of the machine's transactions, and those are the differences between what was told last and what is to be told now. There are five:

    {"time":1798027200,"enter":{"program":"builder 12","processors":8,"memory":15990,"still":"","daemons":[{"work":"shop 84","step":"planning","title":"Let the cart keep its items for a week"},{"ended":""}]}}
    {"time":1798027500,"is":{"daemon":2,"work":"shop 85","step":"planning","title":"Show the price with tax"}}
    {"time":1798028160,"is":{"daemon":2,"ended":"shop 85: refused"}}
    {"time":1798028100,"note":"the disk is full"}
    {"time":1798029000,"leave":true}

- `enter`: the machine is there, or there again, with this program and these daemons. It is told when the program, the processors, the memory (in megabytes) or the number of daemons is another one than before, and after a `leave`.
- `is`: this daemon, counted from 1, is at this step of this work, or is free.
- `note`: everything stands still, and why. An empty one says that it goes on.
- `leave`: the machine has gone for good.

The state that comes of them has the same names, and `left`. Each daemon has two times more: `since` when it is at this step or free, and since when it is at this work or free (`began`):

    {"program":"builder 12","processors":8,"memory":15990,"still":"","left":false,"daemons":[{"work":"shop 84","step":"measuring","title":"Let the cart keep its items for a week","since":1798028160,"began":1798027200},{"ended":"shop 85: refused","since":1798028160,"began":1798028160}]}

The last 20 transactions are kept as they are. The older ones are folded into a state, so nothing grows.

## The packet: what a machine tells the others

Two lines, each with its newline. The first is an object, the second the signature of ML-DSA-87 (FIPS 204) in base64 over the bytes of the first without the newline, with the context `rattle-ledger 1`.

    {"form":1,"name":"one-4003a426a09cd579","at":1798028180,"sure":1798028090,"left":false,"key":"5F/8jMc9uIXc…","state":{"program":"",…},"log":[{"time":1798027200,"enter":{…}},…]}
    Tgja7xDrhR51…

- `name` is a label, `-`, and the first 16 hexadecimal digits of SHAKE256 of the public key. The label has at most 15 of the characters `a`–`z`, `0`–`9` and `-`. So a name says itself whose it is, and nobody else can take it.
- `key` is the public key in base64 (2,592 bytes). The signature has 4,627 bytes.
- `at` is when the packet was made, and greater than in every packet before it. `sure` is the `at` of an earlier packet that the board took, at least 90 seconds before.
- `left`: the machine has gone for good.
- `state` is what the older transactions came to, and `log` has the last 20.

A packet counts at the place `NAME` if and only if it is two lines, its `name` is `NAME`, `key` gives this name, and the signature holds. Of two packets of one name the one with the greater `at` counts. Whatever else lies at a place changes nothing: what was known of the machine before stays, and the answer lists the place as one that can't be read.

`name`, `at`, `sure`, `left` and `key` mean the same in every form. So a machine that speaks a newer form is still known to be there, and the answer says that what it is at can't be read here.

With two daemons a packet has about 10 KB, of which 9.6 KB are key and signature.

## The board

A git repository that is private, with two kinds of refs. Nothing else in it is read or changed, so it can be one that is used for something else.

| ref | what it is | who writes it |
| --- | --- | --- |
| `refs/luci/nodes/NAME` | the newest packet of this machine | this machine alone |
| `refs/luci/claims/WORK` | who does this work | whoever takes it |

Each is a commit without a parent and with an empty tree, and its message is the text. So nothing piles up: what is replaced belongs to no ref any more, and git throws it away. Every write is `git push --atomic --force-with-lease=REF:VALUE` with the value that is replaced, or none for a new place. So the board never takes a write from somebody who hasn't seen what is there.

A person who wants to forget a machine for good deletes its ref.

A folder with a bare repository is a board as well.

## The claim

    {"form":1,"work":"shop-84","name":"one-4003a426a09cd579","at":1798028180}

One line with its newline, at `refs/luci/claims/shop-84`. `work` has 1 to 100 of the characters `a`–`z`, `0`–`9` and `-`. Whoever takes a work writes this where nothing is, or where a claim is whose machine has given no sign for 3,600 seconds. Each later write about the work goes in one push together with the claim's ref, with its value as the lease, so who has lost the claim can write nothing more about it. One that can't be read belongs to somebody else. This program takes no claims yet; the unit `claim` says what a claim is worth.

## The answer

`GET /` with the header `Authorization: Bearer KEY`. It is one text, for persons and for programs that read as persons do:

    2 of 3 machines are here, 1 of their 2 daemons are at work. Board read: 5 s ago.
    one-4003a426a09cd579 says so at 2026-12-23T12:16:20Z.

    one-4003a426a09cd579 is here, heard 0 s ago: builder 12, 8 processors, 15990 MB
      1  shop 84, Let the cart keep its items for a week: measuring (for 20 s; begun 16 min ago)
      2  free for 20 s, after shop 85: refused

    three-4438fa1940e7d6e2 is here, heard 4 min ago: stands by without a program, 2 processors, 1990 MB

    two-4a03282d2f7f6494 is silent since 2026-12-23T11:10:00Z, 1 h 6 min ago. When it was heard last: builder 11, 4 processors, 7950 MB
      1  free for 1 h 10 min
      2  blog 7, Sort the posts by date: writing, try 2 (for 1 h 10 min; begun 1 h 10 min ago)

    What happened last, newest first:
      2026-12-23T12:16:00Z  one-4003a426a09cd579  goes on
      2026-12-23T12:16:00Z  one-4003a426a09cd579  daemon 2 is free, after shop 85: refused
      2026-12-23T12:16:00Z  one-4003a426a09cd579  daemon 1 is at shop 84: measuring
      2026-12-23T12:15:00Z  one-4003a426a09cd579  stands still: the disk is full
      …

- A machine is **silent** if the board's clock is more than 900 seconds past its last sign. That clock is the newest `sure` of all machines, so it stands still while the board takes nothing from anybody, and then nobody is called silent. It has **left** if it said so. Of both it is told what they were at when they were heard last, with the times of then.
- Lines that begin with `! ` stand above everything else if something is wrong with this answer: the board wasn't read for more than 300 seconds, or not since the program began; it can't be read or written, and what git says; this machine's disk refuses something. The first line without `! ` is always the one with the counts.
- `These places of the board can't be read: ` and `No sign for more than a week: ` name machines at the end, if there are any.
- What happened last are the last 20 transactions of all machines together.

A question without the key, or with a wrong one, gets 401 and `a key is needed`. Every other question with the key gets 404 and `there is only GET /`.

## The home

A folder with these files. The program makes all but `settings.json` and `now`, and all that it makes can be read by its owner alone:

| file | what it is | if it is missing or can't be read |
| --- | --- | --- |
| `settings.json` | what a person sets, see below | missing: no board. Unreadable: the program doesn't start, and says why |
| `now` | see above | see above |
| `key` | 32 random bytes that make this machine's key. It never leaves the machine | missing, or of another length: the machine gets a new key, so another name |
| `own.json` | this machine's own log | the log begins anew. If there is a packet in this machine's place, it no longer knows it as its own, and so it gets a new key and another name |
| `page-key` | the KEY for the answer: one line. It is read at each question, so a new one needs no new start | missing or empty at the start: a new one is made. Later: nobody gets an answer |
| `board/` | git's copy of the board | it is made anew at the next look |
| `packet` | the packet that was written last | nobody reads it |

`own.json`:

    {"form":1,"name":"one-4003a426a09cd579","mine":["8a4ae65fbf2d1a0d4d8a5f7f7d1c6f6b1e3b1f0a","0bba8257a0816d90dec46781b60fb23ee34061b1"],"state":{…},"log":[…]}

A `key` or an `own.json` that is there, but that Linux doesn't give, as with a disk that fails, ends the start with a sentence: a machine doesn't give up its name for that.

`state` and `log` are as in the packet. `mine` has the last ten values that this home knew or tried to put into its place on the board. If the place holds another one, somebody else writes with the same key: this home is a copy of another one, or has been copied, or was brought back from a backup. Then it takes a new key at once and goes on as a machine of its own, and the other keeps the name. The file is replaced as a whole whenever something in it changes, and always before a push.

`settings.json`, all names optional:

    {"board":"https://example.com/you/board.git","label":"attic","port":8471}

- `board`: the `https://` address of the repository, or the whole path of a folder, beginning with `/`. An address with a login in it is refused. Without a board the program tells only of its own machine.
- `label`: what the machine is called in its name. Otherwise it is the host's name. It counts only when the machine gets its name, at the first start.
- `port`: where the answer is given, on 127.0.0.1 only. Otherwise 8471.
