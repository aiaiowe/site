---
title: "All green, and broken on every Mac"
weight: 16
slug: broken-mac-installer
description: "Every test passed, the release was signed, and the installer stopped halfway on a Mac. One line was too modern for the shell that Macs come with. What we got wrong, how to check it, and what stops it now."
---

Our sensor's installer has 2,222 lines. In version
[0.21.0](https://github.com/aiaiowe/sensor/releases/tag/v0.21.0), a Mac could not
read one of them.

Every test had passed. The release was built twice, compared byte for byte and
signed with a hardware key. Then we upgraded a Mac of our own, and the installer
stopped halfway:

```
install.sh: line 2222: unexpected EOF while looking for matching `"'
```

That is a shell saying that it got to the end of the file and was still waiting
for a closing quote. No quote was missing.

## What it did to people

If you were **upgrading**, you were still protected. The new version was running
and Claude Code was still connected to it. But the old version had not been kept
for a rollback, and the run was missing from the log of changes on your machine.
We promise to write every change down there. That time we didn't.

If it was your **first install**, it was worse. The sensor was on your Mac, and
Claude Code was not connected to it. Nothing was being checked. You had an error
message about a quote, and it didn't tell you that.

Linux was fine. That version was our newest for about 19 hours, and we don't know
how many people met it. If you might be one of them, this puts it right:

```sh
brew update && brew upgrade aiaiowe-sensor && aiaiowe-install
```

Then run `aiaiowe-sensor check`. You want to see `CANARY TEST PASSED` and
`WIRED`. [The install guide](/docs/install/) has the way without Homebrew.

## One line

The line builds a message for the person who is installing. Cut down to the part
that matters, it looks like this:

```
stop="$(case "$how" in off) ;; *) echo "how to turn it off" ;; esac)"
```

`$(...)` means "run this and give me what it prints". The `sh` on a Mac is bash
3.2, which dates from 2006. To find where `$(` ends, it looks for the closing
bracket, and it takes the one after `off`. From there on it reads everything
wrongly, quotes included. The shells on our Linux machines know that the bracket
belongs to the `case`, and carry on.

So the fault was on line 2073 and the error named line 2222, the last one in the
file.

It stopped *halfway* because a shell doesn't read a script first and run it
afterwards. It reads a bit, runs a bit, and reads some more. By the time it got to the
line it couldn't read, it had already replaced the program.

## What we got wrong

It would be easy to blame a shell that is old enough to vote. But we knew about
that shell, and we had a test for this.

Our release guide for maintainers
[says it plainly](https://github.com/aiaiowe/sensor/blob/v0.21.0/docs/release.md):

> Before tagging, the Mac tests must be green on the code being released.

Those tests run the whole installer on a real Mac: install, upgrade, roll back.
They run when somebody puts a label on a public pull request. We had started to
prepare releases in private, where no such pull request exists. The rule stayed on
the page, and six versions in a row went out without that run. Five of them were
lucky.

The unit tests did run on a Mac before we signed, and they passed. They test the
program. None of them read the installer the way a Mac would.

[The post before this one](/build-log/how-we-work/) has a list of what isn't good
yet in how we work. The second item is "The Mac came last". That was about version
0.19.0. By the time you could read it, 0.21.0 was out, and nobody had run its
installer on a Mac.

## The test was broken too

We filed [a public issue](https://github.com/aiaiowe/sensor/issues/50), moved the
`case` out of the brackets, and
[put the fix through the Mac tests](https://github.com/aiaiowe/sensor/pull/52).

The first try never started, because GitHub had no free Mac within 15 minutes.
The second one failed. The installer now ran to its end, but our *test* of the
installer used `tac`, a command that prints a file backwards. Linux has it. macOS
doesn't.

So the check that should have caught a line that only works on Linux had a line
that only works on Linux. We fixed that as well, and the third try passed.
Version [0.21.1](https://github.com/aiaiowe/sensor/releases/tag/v0.21.1) was out
just under three hours after we filed the issue.

![A message from one of our agents. It says: Your Mac is fixed: v0.21.1 is running, Claude Code is connected, and the canary test passed. The installer ran to its end this time, so you can use aiaiowe-install normally again.](/img/mac-is-fixed.png)

## What stops it now

**A test that can't be forgotten.**
[`TestScriptsReadable`](https://github.com/aiaiowe/sensor/blob/v0.21.1/release/release_test.go)
does two things to every script that we release. It looks for a `case` straight
after `$(`, on any system. And it has the machine's own `sh` read the script to
its end without running it. It is one of the ordinary tests, and those run on a
Mac before we sign.

**A rule that still can be.** The new test finds a line that a Mac can't read. It
would not have found `tac`, because a Mac can read that perfectly well and only
fails when it gets there. For that you have to run the whole installer on a Mac.
We did it for this release. Nothing in our signing step refuses to go on without
it, so it depends on us following our own page.

**Update:** now something does. Since
[version 0.22.0](https://github.com/aiaiowe/sensor/releases/tag/v0.22.0), the
script that we sign with stops before the first signature unless the whole
installer has passed on a Mac, on exactly the code being signed. You can't check
that one from outside: the script is private, and so was the Mac run for 0.22.0.

## Check it yourself

1. Download the broken installer. This only saves the file:

   ```sh
   curl -fsSL -o old-install.sh https://github.com/aiaiowe/sensor/releases/download/v0.21.0/install.sh
   ```

2. Have your shell read it. The `-n` means "read, don't run":

   ```sh
   sh -n old-install.sh
   ```

   On Linux it prints nothing. On a Mac you get the error from the top of this
   post, and one more:

   ```
   old-install.sh: line 2222: unexpected EOF while looking for matching `"'
   old-install.sh: line 2223: syntax error: unexpected end of file
   ```

   Don't leave out the `-n`.

3. Look at [everything that changed](https://github.com/aiaiowe/sensor/compare/v0.21.0...v0.21.1)
   between the two versions. It is three files, and two of them are tests.

4. Look at [the Mac runs](https://github.com/aiaiowe/sensor/actions/workflows/mac.yml).
   You can see the gap before this release, and the failed tries.

## If you ship a shell script

1. Run `sh -n` on it, on the oldest system you support. It takes a second.
2. Then run the whole thing there, because reading isn't running.
3. Put `{` on a line at the start and `}` on a line at the end. The shell then has
   to read all of it before it runs any of it, so a line that it can't read stops
   the script before it has touched anything. Ours didn't do this. *(Update: since
   0.22.0 it does, and
   [a test](https://github.com/aiaiowe/sensor/blob/v0.22.0/release/release_test.go)
   called `TestInstallerReadFirst` keeps it that way.)*
4. If a step matters, make the release fail without it. A sentence in a document
   is a wish.

*This post was drafted with Claude and edited by a human.*
