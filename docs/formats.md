# Formats

What the program reads and writes. The texts are JSON in UTF-8. The answer, the file `page-key` and the second line of a packet are no JSON, and the file `key` is no text: what they are stands below. A time is a whole number of seconds since 1970 by the board's clock.

These rules hold for every text that is read:

- A name that isn't known is left out. What is missing is an empty text, 0, an empty list or `false`.
- A value of another kind than said here makes the whole text unreadable. So does a name that comes twice in one object, and a list with more than 100 items.
- `form` is 1. A text with another `form` counts as unreadable, and the reason given is `this has form 2, and this program knows form 1`. A name in form 1 never gets another meaning; a new name can come without a new form.

What happens with an unreadable text is said for each one below. Only `settings.json` keeps the program from starting.

## `now`: what the daemons' program says

One file, `HOME/now`, written by the program whose daemons are told of, and by nobody else. It is the whole of what this program has to do:

    {"form": 1, "program": "builder 12", "still": "",
     "ended": "2026-12-23T12:16:00Z shop 85, Show the price with tax: waits for your vote\n2026-12-23T09:30:00Z shop 83, Sort the shelves by size: merged as version 83",
     "daemons": [{"work": "shop 84", "step": "measuring", "title": "Let the cart keep its items for a week"}, {}]}

- `program`: what it is called, with its version.
- `still`: a sentence that says why nothing goes on with any daemon, or empty.
- `ended`: the works that ended last, or wait for somebody, each on a line of its own: `MOMENT WORK, TITLE: STATE`. At most 20 are enough, and first those that wait for somebody, however old they are. The moment is since when the work has this state. The state is in the words that a person needs. The ledger doesn't look into these lines, and an answer shows them as they are.
- `daemons`: all of them, always in the same order, since a daemon is its place in the list. One at work has `work` (what a person calls the work, not empty), `step` and `title`. One without `work` is free.

There are no times of the daemons in it: the ledger knows these itself. `ended` is cut after 4,000 characters, and every other text after 200.

The file is replaced as a whole: written beside, then renamed. It is written at each change, once a second at most, and at least once a minute.

| the file | what is told of the machine |
| --- | --- |
| is there and new | what it says |
| is there, but its time hasn't changed for more than 180 seconds | the same, and that it stands still: `its program gives no answer`. Of a time in which the whole machine slept at most 60 seconds count |
| can't be read, has another form, has more than 1,000,000 bytes, or is no plain file | what was said before, and that it stands still: `the file of its program can't be read: ` and why |
| isn't there | that it stands by without a program, with no daemons |

## What a machine is at, and its transactions

Nobody writes down what a machine is at. It is what its transactions come to, one after the other, and those are the differences between what was told last and what is to be told now. There are four, here with two of the second one:

    {"time":1798027200,"enter":{"program":"builder 12","still":"","ended":"2026-12-23T09:30:00Z shop 83, Sort the shelves by size: merged as version 83","daemons":[{"work":"shop 84","step":"planning","title":"Let the cart keep its items for a week"},{"work":"shop 85","step":"judging","title":"Show the price with tax"}]}}
    {"time":1798028160,"is":{"daemon":1,"work":"shop 84","step":"measuring","title":"Let the cart keep its items for a week"}}
    {"time":1798028160,"is":{"daemon":2}}
    {"time":1798028160,"note":{"still":"","ended":"2026-12-23T12:16:00Z shop 85, Show the price with tax: waits for your vote\n2026-12-23T09:30:00Z shop 83, Sort the shelves by size: merged as version 83"}}
    {"time":1798029000,"leave":true}

- `enter`: the machine is there, or there again, with this program and these daemons. It is told when the program or the number of daemons is another one than before, and after a `leave`.
- `is`: this daemon, counted from 1, is at this step of this work, or is free.
- `note`: why everything stands still, or nothing if it goes on, and the works that ended last.
- `leave`: the machine has gone for good.

The state that comes of them has the same names, and `left`. Each daemon has two times more: `since` when it is at this step or free, and since when it is at this work or free (`began`):

    {"program":"builder 12","still":"","ended":"2026-12-23T12:16:00Z shop 85, Show the price with tax: waits for your vote\n2026-12-23T09:30:00Z shop 83, Sort the shelves by size: merged as version 83","left":false,"daemons":[{"since":1798028160,"began":1798027200,"work":"shop 84","step":"measuring","title":"Let the cart keep its items for a week"},{"since":1798028160,"began":1798028160}]}

## The packet: what a machine tells the others

Two lines, each with its newline. The first is an object, the second the signature of ML-DSA-87 (FIPS 204) in base64 over the bytes of the first without the newline, with the context `rattle-ledger 1`.

    {"form":1,"name":"attic-4a03282d2f7f6494","number":1798028180,"at":1798028180,"left":false,"key":"ninqkrkpG+Eu…","state":{"program":"builder 12",…},"log":[{"time":1798027200,"enter":{…}},…]}
    DLMPECQ6tQco…

- `name` is a label, `-`, and the first 16 hexadecimal digits of SHAKE256 of the public key. The label has at most 15 of the characters `a`–`z`, `0`–`9` and `-`. So a name says itself whose it is, and nobody else can take it.
- `number` is greater than in every packet of this machine before it. It is the time, or one more than the last number if that is greater.
- `at` is when the packet was made.
- `left`: the machine has gone for good.
- `key` is the public key in base64 (2,592 bytes). The signature has 4,627 bytes.
- `state` is what the machine is at, all of it, and `log` has its last 20 transactions since the program began.

A packet counts at the place `NAME` if and only if it is two lines, its `name` is `NAME`, `key` gives this name, and the signature holds. Of two packets of one name the one with the greater `number` counts. Whatever else lies at a place changes nothing: what was known of the machine before stays as long as the program runs, and the answer lists the place as one that can't be read.

`name`, `number`, `at`, `left` and `key` mean the same in every form. So a machine that speaks a newer form is still known to be there, and the answer says that what it is at can't be read here.

This packet has 10,818 bytes, of which 9.6 KB are key and signature.

## The board

A git repository that is private and holds nothing else, with two kinds of refs:

| ref | what it is | who writes it |
| --- | --- | --- |
| `refs/luci/nodes/NAME` | the newest packet of this machine | this machine alone |
| `refs/luci/claims/WORK` | who does this work | whoever takes it |

Each is a commit without a parent and with an empty tree, and its message is the text. What is replaced belongs to no ref any more. Every write is `git push --atomic --force-with-lease=REF:VALUE` with the value that is replaced, or none for a new place. So the board never takes a write from somebody who hasn't seen what is there.

The board can be deleted and made anew, empty, at any time: within a minute or two every machine that is there has written its place again. What is lost are the claims, and what was known of machines that are off. To forget one machine for good, a person deletes its ref.

A folder with a bare repository is a board as well. It tells no time, so then the clocks of all machines have to be right.

## The claim

    {"form":1,"name":"attic-4a03282d2f7f6494","number":3,"at":1798028180}

One line with its newline, at `refs/luci/claims/WORK`. `WORK` has 1 to 100 of the characters `a`–`z`, `0`–`9` and `-`, and the programs that share the works agree on it. This program takes no claims; the unit `claim` says what a claim is worth, for those that do:

- Whoever takes a work writes this where nothing is, or where a claim is whose `at` is more than 3,600 seconds before the taker's `sure` time, or more than 60 seconds ahead of the look that found it. The `sure` time is that of a push of its own that the board took at least 90 seconds ago, so it stands still while the board takes nothing. So a claim that nobody writes anew holds a work for about an hour, whatever time it says.
- Each later write about the work puts a new claim there in the same push, with a `number` that is one greater and the time of now as its `at`, and with the old one as the lease. So who has lost the claim can write nothing more about the work. A holder that has nothing to write renews the claim every 25 minutes.
- One that can't be read belongs to somebody else. A person can take off any claim by deleting its ref.

## The answer

`GET /` with the header `Authorization: Bearer KEY`. It is one text, for persons and for programs that read as persons do:

    2 of 3 machines are here, 1 of their 2 daemons are at work. Board read: 5 s ago.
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

    cellar-c93917ab12019be8 is here, heard 4 min ago: stands by without a program

- A machine is **silent** if the `at` of its newest packet is more than 900 seconds from now, in either direction. It has **left** if it said so. Of a silent one it is told what it was at when it was heard last, with the moments of then.
- Lines that begin with `! ` stand above everything else if something is wrong with this answer: the board can't be reached, what git says, this machine's disk refuses something, or no machine that is here has a program that works.
- The first line without `! ` counts: the machines that are here and all that are known, how many of those here stand still if one does, and how many of their daemons are at work. Those of a machine whose program gives no answer don't count as at work.
- Below its daemons each machine has what it says in `ended`. So what a machine said that is off since long is told as what was known then, and not as what is so.
- A control character in any text becomes a blank, so nobody can add a line.

While the board can't be reached for more than five minutes, the others are told in the past, as they were at the last look:

    ! attic-4a03282d2f7f6494 can't reach the board: it was read last at 2026-12-23T12:16:15Z, 3 h 4 min ago. What is said of the others is what was known then.
    ! attic-4a03282d2f7f6494: git: no answer within a minute
    2 of 3 machines were here then, 1 of their 2 daemons were at work. Board read: 3 h 4 min ago.
    attic-4a03282d2f7f6494 says so at 2026-12-23T15:20:20Z.

A question without the key, or with a wrong one, gets 401 and `a key is needed`. Every other question with the key gets 404 and `there is only GET /`.

## The home

A folder that nobody but its user can open, with these files. The program makes all but `settings.json` and `now`:

| file | what it is | if it is missing or can't be read |
| --- | --- | --- |
| `settings.json` | what a person sets, see below | the program doesn't start, and says why |
| `now` | see above | see above |
| `key` | 32 random bytes that make this machine's key. It never leaves the machine | missing, or of another length: the machine gets a new key, so another name |
| `own.json` | this machine's name, the number of its last packet, and what it is at | missing or damaged: the name comes from the label and the key again. If the board has a packet under it, the machine waits for eight minutes and goes on from there |
| `page-key` | the KEY for the answer: one line. It is read at each question, so a new one needs no new start | missing or empty at the start: a new one is made. Later: nobody gets an answer |
| `board/` | git's copy of the board | it is made anew at the next look |
| `packet` | the packet that was written last | nobody reads it |

A `key` or an `own.json` that is there, but that Linux doesn't give, as with a disk that fails, ends the start with a sentence: a machine doesn't give up its name for that.

`own.json`:

    {"form":1,"name":"attic-4a03282d2f7f6494","number":1798028180,"state":{"program":"builder 12","still":"","ended":"2026-12-23T12:16:00Z shop 85, Show the price with tax: waits for your vote\n2026-12-23T09:30:00Z shop 83, Sort the shelves by size: merged as version 83","left":false,"daemons":[{"since":1798028160,"began":1798027200,"work":"shop 84","step":"measuring","title":"Let the cart keep its items for a week"},{"since":1798028160,"began":1798028160}]}}

It is replaced as a whole whenever something in it changes, and always before a push. If the own place on the board has a packet with a greater number, this home isn't the only one that signs with its key, or it has forgotten what it signed, as after it was brought back from a backup. So it writes nothing for eight minutes. If another greater number comes in that time, somebody else is at work with the key: then this home takes a new key and goes on as a machine of its own, with a name that begins with `copy-`. Otherwise it goes on from the packet that is there.

`settings.json`:

    {"board":"https://github.com/YOU/YOUR-BOARD.git","label":"attic","port":8471}

- `board`: the `https://` address of the repository, or the whole path of a folder, beginning with `/`. An address with a login in it is refused.
- `label`: what the machine is called in its name. Otherwise it is the host's name. It counts only when the machine gets its name, at the first start.
- `port`: where the answer is given, on 127.0.0.1 only. Otherwise 8471.
