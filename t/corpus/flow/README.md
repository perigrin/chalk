# Programs for flow types

472 programs, one to a file, with the types that flow analysis must find in them.
They come from the test programs of a paper published on pvm.tools (its repository is private for now), at its commit
`de566fc`. Do not edit one here: correct it there, and copy it again.

| In a program | Means |
|---|---|
| `# TITLE` on line 1 | what it shows |
| `# runs: A \| B` on line 2 | the arguments of each run under perl; without it there is one run, with none |
| `#: EXPR  TYPE` | EXPR has this type at this line |
| `#~ EXPR  TYPE` | the same; the type is wider than what perl shows |
| `#! EXPR  TYPE`, `# certain:`, `# possible:` | what only a type checker reports. Chalk has none, so nothing here reads them |

`lib/Unseen.pm` stands for code that cannot be read. An analysis gets no graph of it.

`refused.tsv` lists each program Chalk refuses, and why.
`differs.tsv` lists each program whose compiled form does not print what perl prints, and why:
"silent" is a wrong answer, "stops" ends the program with a message.
`narrower.tsv` lists each mark whose type is too narrow, which is an error, and its cause.
`t/lib/Chalk/Test/FlowCase.pm` reads the programs.
