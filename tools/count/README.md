# Where the time of a check goes

Copied from `scripts/count` of [perl5-rhei](https://github.com/perigrin/perl5-rhei), branch `version-5`, commit `cfbeb43`. It lives here too until there is a shared home for such tools. What is changed or added here:

- `--rhei` says where perl5-rhei is checked out, as `Rhei.xs` isn't in this repository.
- `--own REGEX` gives the calls to the subs whose full name matches, and why the reading ended. The other figures are over all that a file loads.
- `drive-old.pl` lowers one small program through the builder in use, so that the count sees its subs as they are really called.
- `groups.pl` gives the largest group of subs that call each other.

This builds a copy of `Rhei.xs` with a count in it, runs it on files, and sums up what it says. The module itself is not changed.

    perl tools/count/count.pl --rhei /path/to/perl5-rhei --out /tmp/count --lib lib $(cat tools/count/chalk-files)
    perl tools/count/count.pl --out /tmp/count --sum    # only the tables, from the runs that are there

`--out` must be a new directory. Each file is run two times: once for the time, and once to look at the calls, as that takes time itself. A run stops after
90 seconds of reading; `CNT_T` in the environment changes that. `--jobs` says how many run together (3). All 19 files take about ten minutes.

`example.pl` is a small program to try it on: `--lib tools/count example.pl`.

## The first count, to compare with

| | |
|---|---|
| Date | 2026-12-31 |
| Rhei | `43e7536` (version 5) |
| Chalk | `5b84640c57a9b056a23159a72dde4b461f08a344`, of 2026-12-29, branch `pu` |
| Files | the 19 in `chalk-files`: those that stopped at a limit of time or memory |
| Machine | 4 processors, 15 GB, perl 5.44.0 with threads |

| Activity | Name in the table | Share of all time |
|---|---|---|
| Passing the state into and out of calls | state | 59.0% |
| Reading a sub again, for one call | follo | 10.6% |
| Reading a sub again that many calls share | share | 17.0% |
| The arguments and variables of a call | args | 5.8% |
| Reading a sub for the first time | first | 2.6% |
| Recursive subs that settle | settl | 2.3% |
| All the rest | join, any, other | 2.6% |

[The design for two passes](https://github.com/perigrin/perl5-rhei/blob/version-5/docs/designs/two-pass-type-checking.md) says what follows from it.

## What the second table says

The share of the calls that a summary of the sub could not answer as it is:

- **overlap**: the call writes to something that two ways lead to, such as two arguments, or an argument and a package variable;
- **tested**: the sub tests its argument, calls it, or calls a method on it;
- **either**: one of the two, or both.

## What to know before you trust it

- A file that stops at a limit is counted up to there, and not to its end.
- Seconds differ from machine to machine. Compare the shares, and run nothing else beside it.
- Of the calls from one place to one sub only some are looked at (the 1st, 2nd, 4th, and so on, up to 8), and what they show counts for all of them.
- It does not look at whether what was written is read again by the other way.
- `patch.pl` finds its places in `Rhei.xs` by their text. If the code has changed there, it stops and names the place. It fits `43e7536`, so check
  that commit out to repeat the first count.
