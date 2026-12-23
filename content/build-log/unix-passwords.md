---
title: "The day everyone's password was the message of the day"
weight: 9
slug: unix-passwords
description: "How Unix got its passwords: a file only root could read, an idea from Cambridge, a wartime cipher machine, a pinch of salt, and a chess move that held out until 2019."
---

One afternoon in the 1960s, people logging in to MIT's time-sharing computer
were greeted with everybody's password.

Most of what your laptop does with your password today comes out of that kind
of accident and the twenty years after it. The people who were there are
leaving us, and the story gets a little neater each time it is retold. So we
went back to the papers and manuals. This is the next in our occasional series
on the security classics, and we have marked where the record disagrees with
itself.

## A lock for each user

MIT's Compatible Time-Sharing System, CTSS, let many people share one very
expensive computer. Each had private files, so each needed a lock: a password.
It is often called the first computer password.

The passwords sat in a file called `UACCNT.SECRET`, and it did not stay
secret. A PhD student named Allan Scherr had been given about four hours of
machine time a semester, and his simulations needed far more. In 1962, by
[his own later account](https://history.computer.org/pubs/2011-06-ctss.pdf)
(page 36), he put in a punched card one Friday night asking for the password
file to be printed. Early on Saturday he took the listing out of the filing
cabinet.

Then came the famous one. CTSS allowed one person at a time to work in a
directory. Fernando Corbató, who led the project, let his system programmers
talk him into an exception for the system directory. They promised to be
careful. But the text editor still used the same temporary file name for
everyone. Two of them edited at once, the files were swapped, and the password
file became the message of the day.
[Corbató told the story](https://fermatslibrary.com/s/on-building-systems-that-will-fail)
in his Turing Award lecture as an example of an early assumption being
forgotten. Robert Morris, who comes into this story shortly, was logged in at
the time.

## Unix starts with a locked box

The first Unix manual has a page for the password file, dated 3 November
1971. It lists the fields, then
[says](https://www.nokia.com/bell-labs/about/dennis-m-ritchie/man51.pdf):
"This file, naturally, is inaccessible to anyone but the super-user."

*Naturally*, because the passwords in it were the real ones. Robert Morris and
Ken Thompson later explained why that was not good enough, in
[Password Security: A Case History](https://doi.org/10.1145/359168.359172),
published in 1979. A locked file still gets copied to backup tapes. It is still
open to anyone with privileges, and to any accident like the one at MIT.
Keeping a secret file secret for ever is a bad plan.

The better plan was not to keep the secret at all. Scramble the password in a
way that can't be unscrambled, and store only the result. When someone logs
in, scramble what they type and compare.

That idea was not born at Bell Labs. Morris and Thompson credit a 1968 book by
Maurice Wilkes of Cambridge. Doug McIlroy, their Bell Labs colleague,
[wrote](https://mcilroy.cs.dartmouth.edu/reader.pdf) that "from Cambridge,
England, came the idea of password encryption that went into v3", the third
edition of Unix, from 1973. The IEEE
Computer Society's history pages
[credit Roger Needham](https://history.computer.org/pioneers/needham.html),
who worked on Cambridge's Titan computer.

## A war machine, then a slower one

For the scrambling, Unix first borrowed a program that imitated the
[M-209](https://en.wikipedia.org/wiki/M-209), a mechanical cipher machine the
US Army carried in the Second World War. Used the ordinary way it was too easy
to undo, so they turned it round: the password became the key, and the
message was a constant.

It worked, and it had an odd flaw. It was too good at its job. One guess took
about 1.25 milliseconds on a PDP-11/70, so an attacker could try a dictionary
of 250,000 words in five minutes.

Then they looked at what people actually chose. Out of 3,289 passwords:

| What people picked | How many |
| --- | --- |
| One character | 15 |
| Two characters | 72 |
| Three characters | 464 |
| Four letters or digits | 477 |
| Five letters, all one case | 706 |
| Six lower-case letters | 605 |
| A word in a dictionary or list of names | 492 |

That is 2,831 of them, or 86%, that a patient attacker would find. The
results, they wrote, "were disappointing, except to the bad guy."

Letting a computer choose did not save one site either. Its passwords were
eight random letters and digits, which should have taken 112 years to search.
But the random number generator had only 32,768 starting
points. All the passwords fell in about a minute. If that sounds
familiar, it is a cousin of the mistake
in [our timestamp lottery post](/build-log/timestamp-lottery/), decades earlier.

## Slow it down, add salt

The paper describes what they did about it, and the new scheme shipped in the
seventh edition of Unix in 1979. Three of the ideas still shape how passwords
are checked:

1. **Be slow on purpose.** They moved to the new DES cipher and ran it 25
   times over. You log in once and never notice. An attacker pays on every
   guess.
2. **Add salt.** Each password is mixed with a random 12-bit number, stored
   beside the result. Two people with the same password no longer look the
   same, and a dictionary scrambled in advance has to be made 4,096 times over.
   Salt does not make one person's weak password any stronger, and the paper
   says so. (The random number came from the clock. We have
   [views on that](/build-log/timestamp-lottery/), but salt is not a secret, so
   it does no harm here.)
3. **Say no at the same speed.** Early on, login only did the slow work if the
   user name was real, so a wrong name was refused about half a second sooner.
   That told a stranger which names existed. The fix was to do the work every
   time.

They also made the whole design public and invited people to attack it.

## Back in the box

With nothing readable in it, the password file could be opened to everyone.
The seventh edition manual
[says it](https://typewritten.org/Manual/Bell/UNIX/V7/man5/passwd.html) "can
and does have general read permission", because the passwords are encrypted.

Computers got faster. In November 1988 the first big internet worm
[read that open file](https://www.cs.unc.edu/~jeffay/courses/nidsS05/attacks/seely-RTMworm-89.html)
on the machines it reached and guessed its way through it, with a list of 432
favourite passwords and a scrambling routine nine times faster than the
standard one. Its author was the son of Robert Morris.

Morris and Thompson had seen this coming. Their 1979 paper says it is "worth
some effort to conceal even the encrypted passwords", and by 1988 the hashes
were going back behind a lock.
[Notes posted in the month of the worm](https://groups.google.com/group/alt.sources/msg/cd6b178f686ad221)
describe a separate file in AT&T's System V Release 3.2, `/etc/shadow`,
readable only by root. After 17 years the file was, naturally, inaccessible to
anyone but the super-user. This time it was scrambled as well.

## The chess move

In 2014 a developer found an old password file in a dump of the BSD source,
with [the hashes of many of the Unix pioneers in it](https://leahneukirchen.org/blog/archive/2019/10/ken-thompson-s-unix-password.html).
Many were weak and fell quickly. Ken Thompson's did not. In 2019 somebody finally got it,
after [more than four days](https://www.tuhs.org/pipermail/tuhs/2019-October/018917.html)
on a graphics card trying around 930 million guesses a second.

You can check the answer yourself:

```sh
perl -e 'print crypt("p/q2-q4!", "Zg"), "\n"'
```

We got `ZghOT0eRm4U9s`, which is the hash from the file. The first two
characters are the salt. The rest is a chess opening, pawn to queen four, from
a man who also built champion chess computers. (Some newer systems have
dropped this old scheme, so you may get nothing back.)

Thompson's whole reply was one word:
["congrats."](https://www.tuhs.org/pipermail/tuhs/2019-October/018921.html)
Not everyone was amused: one old colleague called the exercise
["distasteful"](https://www.tuhs.org/pipermail/tuhs/2019-October/018930.html).

## What we can't settle

| The question | What the record says |
| --- | --- |
| When did CTSS print everyone's password? | Morris and Thompson say "the early 60s". Corbató gives no date. Tom Van Vleck, who had to change the passwords afterwards, has written both [1965, at 4 PM](https://www.multicians.org/security.html), and [1966, at 5 PM](https://history.computer.org/pubs/2011-06-ctss.pdf). He is sure it was a Friday |
| Who first thought of storing only the scrambled password? | Bell Labs credits Cambridge. Van Vleck says the CTSS accident was the source of the idea. Both could be true |
| How was it stopped? | Van Vleck says a user, Bill Mathews, saw the passwords coming out and crashed the machine on purpose. Corbató says it ran for 15 or 20 minutes until a user rang the administrator |
| Was CTSS first with passwords? | It is often said. We found no proof |
| Did Scherr really print the file? | We have only his word, given decades later |

## Where the road goes

Follow this story far enough and you meet the same man coming the other way.
In 1984, five years after the password paper, Thompson published his own
Turing Award lecture,
[Reflections on Trusting Trust](https://doi.org/10.1145/358198.358210). He
described a compiler that, when it built the Unix login program, quietly added
a second password that always worked. The hash, the salt and the locked file
could all be perfect, and it would not matter. "You can't trust code that you
did not totally create yourself."

There is a smaller lesson too. In 1971 the passwords were plain text, but at
least only root could read them. Now look at the `.env` file in your project.
It is plain text as well, and by default every program you run can read it, including
your AI agent. On that one, we have gone backwards.

*This post was drafted with Claude and edited by a human.*
