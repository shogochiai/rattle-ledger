# Running it on a machine

One program, `ledger`, on each machine. It needs Linux on x86-64, git 2.32 or newer, and one private repository that all of the machines can push to. Everything that it says and keeps is in docs/formats.md.

## The first machine

1. Make an empty private repository for the ledger alone. It is the board on which the machines meet.
2. Let git log in there by itself, as the user who will run the program. On GitHub that is `gh auth login`, and then once `gh auth setup-git`. The program never sees a login and asks nobody for one. The login has to come from such a helper of git (`credential.helper`) or from `~/.netrc`. With an address for ssh the program can't tell the board from a public one, and writes nothing.
3. Make a folder for its home, for this user alone, and in it `settings.json`:

       {"board":"https://github.com/YOU/YOUR-BOARD.git"}

   `label` names the machine, or else its host's name does. `port` is 8471 if nothing else is said.
4. Run `ledger run HOME` as a service, such as this one for systemd:

       [Unit]
       Description=ledger
       After=network-online.target
       Wants=network-online.target

       [Service]
       User=YOU
       Environment=HOME=/home/YOU
       ExecStart=/usr/local/bin/ledger run /var/lib/ledger
       UMask=0077
       Restart=always
       RestartSec=10

       [Install]
       WantedBy=multi-user.target

   git finds its login by `HOME`. If any part of the program fails for a fault, all of it ends, and the service starts it again. It can be killed at any moment.

## Another machine

The same steps with the same address. It asks nobody, and the others know it after their next look. Never copy a home. If it was copied, the one that writes first keeps the name, be it the old home or the copy. The other one notices that within some minutes, takes a new key and goes on as a machine of its own, with a name that begins with `copy-`. A home that was brought back from a backup goes on under its own name after eight minutes.

## The program with the daemons

It writes the file `now` into the home of its machine, as docs/formats.md says: at each change, at least once a minute, and as a whole. A symbolic link to a file elsewhere will do. Without such a file the machine only stands by: it knows of all others, and answers for them.

## The page

It listens at 127.0.0.1 only. Any machine gives the same answer, so it is enough that one of them can be reached from outside. A tunnel such as `ngrok http 8471`, or a web server with a certificate, stands before it and has to pass on the header `Authorization`:

    curl -H "Authorization: Bearer $(cat HOME/page-key)" https://YOUR-ADDRESS/

The first start makes `page-key`, unless there is one. If the address can move from one machine to another, put the same key into all homes. A new key counts from the next question on.

It answers one question after the other, and nobody holds it for longer than five seconds. While git waits for the board, the page still answers at once, but this machine is told as it was when git began.

## When something is missing

The program goes on in all of these cases, and by itself once the cause is gone. The page says it first, in lines that begin with `! `. The log of the service has the same sentences, once each time, but for two: that the board can't be reached, and that no machine has a program that works. Once none of them is left, it says `all goes well again`.

| what is wrong | what the page says | what goes on |
| --- | --- | --- |
| the board wasn't read since the start | `NAME can't reach the board: it hasn't been read since this program began. What is said of the others is what was known then.` | the page tells what was known at the end of the last run, and when each machine was heard last |
| the board wasn't read for 5 minutes | `NAME can't reach the board: it was read last at 2026-12-23T12:16:15Z, 3 h 4 min ago. What is said of the others is what was known then.` | the same. Once the board is back, the others can be called silent for a minute or two, until each has written again |
| the network, or the server | what git says, such as `git: fatal: unable to access 'ADDRESS': Could not resolve host: github.com` or `git: no answer within a minute` | a try each minute, or each three minutes if the server takes the question and never answers |
| the login has ended, or may only read | a sentence of git that ends with `. Its login isn't taken there`, such as `git: fatal: Authentication failed for 'ADDRESS'. Its login isn't taken there`. Then log git in again, as at the beginning | a try each minute, and no new start is needed |
| no such repository, or one that this login can't see | `git: fatal: repository 'ADDRESS' not found` | a try each minute |
| the repository is public | `Everybody can read this board, so this machine writes nothing there. Make its repository private.` | it reads, and writes nothing |
| the own place has a newer packet than this home remembers | `The board has a newer packet of this machine than it remembers. It writes nothing for eight minutes, to see whether a copy of it is at work.` | the page. Then it goes on by itself, see above |
| the disk is full | `HOME/own.json: No space left on device (os error 28)` | the page tells what this machine is at. Nothing new goes to the board, since a number has to be noted before it is used, so after 15 minutes the others call this machine silent |
| no machine has a program that works | `No machine that is here has a program that works, so nothing goes on.` | the page |
| no file `now` | nothing in these lines. The machine `stands by without a program` | everything |
| `now` isn't written any more | nothing in these lines. After 3 minutes the machine `stands still: its program gives no answer` | everything |
| `now` can't be read | nothing in these lines. The machine `stands still: the file of its program can't be read: ` and why | what was said before stays |
| nonsense at a place of the board | `These places of the board can't be read: ` and their names, below the machines | what was known of that machine stays as long as this program runs. After a new start nothing is known of it until its place can be read again |

An old token, a logout and a login that may only read give three different sentences of git.

These end the start, with one line on standard error and the code 1:

    ledger: another process works with HOME
    ledger: settings.json: this names no board
    ledger: port 8471: Address already in use (os error 98)
    ledger: HOME/key: Is a directory (os error 21)

## An end for good

To take a machine out, stop its service for good (`systemctl disable --now ledger`), and run `ledger leave HOME`. All others then say that it has left. To forget it wholly, delete its ref on the board:

    git push https://github.com/YOU/YOUR-BOARD.git :refs/luci/nodes/NAME

A machine that just ends, sleeps or burns needs none of this. After a quarter of an hour the others call it silent, and it goes on where it was when it comes back.

## What it costs

A look each minute, and a write each five minutes, or each minute while there is news. A packet has about 10 KB, and 9.6 KB of that are a key and a signature, which don't get smaller. The program itself needs about 2 MB of memory. A login helper such as that of `gh` runs once or twice for each look and write.

GitHub keeps what was replaced on the board, though no ref names it any more, for as long as it likes. A quiet machine adds 2 to 3 MB a day, and one with news in every minute at most 14 MB. GitHub recommends [at most 10 GB for a repository and at most 6 pushes a minute](https://docs.github.com/en/repositories/creating-and-managing-repositories/repository-limits). So a board there is for about 30 quiet machines, or for 6 that have news in every minute. The board can be deleted and made anew under the same name at any time: every machine that is there writes its place again within a minute or two.

A board in a folder tells no time, so the clocks of all machines that share it have to be right. One whose clock is more than a quarter of an hour off is called silent by the others.
