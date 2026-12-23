# Running it on a machine

One program, `ledger`, on each machine. It needs Linux on x86-64, git 2.29 or newer, and one private repository that all of the machines can push to. Everything that it says and keeps is in docs/formats.md.

## The first machine

1. Make an empty private repository. The ledger uses it as its board and needs nothing else of it.
2. Let git log in there by itself, as the user who will run the program. On GitHub that is `gh auth login`, and then once `gh auth setup-git`. The program never sees a login and asks nobody for one. The login has to come from such a helper of git (`credential.helper`). With one in `~/.netrc`, or with an address for ssh, the program can't tell the board from a public one, and writes nothing.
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
5. `ledger show HOME` prints what the page says.

## Another machine

The same steps with the same address. It asks nobody, and the others know it after their next look. Never copy a home: a copy notices that another one has the same key, takes a new key, and goes on as a machine of its own.

## The program with the daemons

It writes the file `now` into the home of its machine, as docs/formats.md says: at each change, at least once a minute, and as a whole. A symbolic link to a file elsewhere will do. Without such a file the machine only stands by: it knows of all others, and answers for them.

## The page

It listens at 127.0.0.1 only. Any machine gives the same answer, so it is enough that one of them can be reached from outside. A tunnel such as `ngrok http 8471`, or a web server with a certificate, stands before it and has to pass on the header `Authorization`:

    curl -H "Authorization: Bearer $(cat HOME/page-key)" https://YOUR-ADDRESS/

The first start makes `page-key`, unless there is one. If the address can move from one machine to another, put the same key into all homes. A new key counts from the next question on.

It answers one question after the other. One that says nothing is let go after five seconds.

## When something is missing

The program goes on in all of these cases, and by itself once the cause is gone. The page says it first, in lines that begin with `! `, and so does the log of the service, once.

| what is wrong | what the page says | what goes on |
| --- | --- | --- |
| no board in `settings.json` | `This machine has no board, since settings.json names none. So only this machine is known here.` | the page tells of this machine |
| the board wasn't read since the start | `The board hasn't been read since this program began. What is said of the others is what was known before.` | the page tells what was known at the end of the last run |
| the board wasn't read for 5 minutes | `The board was read last 30 min ago. What is said of the others is what was known then.` | the same. Nobody is called silent for that time once the board is back |
| the network, or the server | what git says, such as `git: fatal: unable to access 'ADDRESS': Could not resolve host: github.com` or `git: no answer within a minute` | a try each minute |
| the login has ended, or may only read | `git: fatal: Authentication failed for 'ADDRESS'. Its login isn't taken there`. Then log git in again, as at the beginning | a try each minute, and no new start is needed |
| no such repository, or one that this login can't see | `git: fatal: repository 'ADDRESS' not found` | a try each minute |
| the repository is public | `Everybody can read this board, so this machine writes nothing there. Make its repository private.` | it reads, and writes nothing |
| the disk is full | `HOME/own.json: No space left on device (os error 28)` | the page tells what this machine is at. Nothing new goes to the board, since a write has to be noted first |
| no file `now` | nothing in these lines. The machine `stands by without a program` | everything |
| `now` is older than 3 minutes | nothing in these lines. The machine `stands still: its program gives no answer` | everything |
| `now` can't be read | nothing in these lines. The machine `stands still: the file of its program can't be read: ` and why | what was known before stays |
| nonsense at a place of the board | `These places of the board can't be read: ` and their names, below the machines | what was known of that machine stays |

These end the start, with one line on standard error and the code 1:

    ledger: another process works with HOME
    ledger: settings.json: board isn't a text
    ledger: port 8471: Address already in use (os error 98)
    ledger: HOME/key: Input/output error (os error 5)

## An end for good

To take a machine out, stop its service for good (`systemctl disable --now ledger`), and run `ledger leave HOME`. All others then say that it has left, and after a week they only name it. To forget it wholly, delete its ref on the board:

    git push https://github.com/YOU/YOUR-BOARD.git :refs/luci/nodes/NAME

A machine that just ends, sleeps or burns needs none of this. After about a quarter of an hour the others call it silent, and it goes on where it was when it comes back.

## What it costs

A look each minute, and a write each five minutes, or each minute and a half while there is news. A packet has about 10 KB, and 12 KB at most in our trials. The board keeps one for each machine and nothing else. The program itself needs about 2 MB of memory.
