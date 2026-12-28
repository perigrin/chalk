# Papers

The research Chalk's design rests on, one row each. "Reuse" is what the copy or
its publisher's page says; "none stated" means no permission to republish was found.

## Memory management

| Paper | What Chalk takes from it | Reuse |
|---|---|---|
| [Perceus](perceus-2020.pdf), Reinking et al., MSR-TR-2020-42 v4 | precise counts, drop and reuse placement | none stated |
| [Memory Management in Lobster](lobster-memory-management.md), van Oortmerssen | ownership worked out at compile time | Apache 2.0 |
| [LXR](zhao-2022-lxr.pdf), Zhao, Blackburn, McKinley 2022 | later: tracing that breaks cycles | CC BY-SA 4.0 |
| [Partial Escape Analysis](stadler-2014-partial-escape-analysis.pdf), Stadler et al. 2014 | later: values that never reach the heap | ACM, personal use |

## The graph (Sea of Nodes)

| Paper | What Chalk takes from it | Reuse |
|---|---|---|
| [A Simple Graph-Based IR](click-paleczny-1995-graph-ir.pdf), Click & Paleczny 1995 | the node graph; memory as a value | ACM, non-commercial copies |
| [Global Code Motion / Global Value Numbering](click-1995-gcm-gvn.pdf), Click 1995 | scheduling | ACM, non-commercial copies |
| [Graal IR](duboscq-2013-graal-ir.pdf), Duboscq et al. 2013 | branches, merges, Phis | none stated |
| [Semantics of the GraalVM IR](webb-2021-graal-ir-semantics.pdf), Webb et al. 2021 | what a branch and a merge mean | CC BY 4.0 |
| [Simple and Efficient Construction of SSA](braun-2013-ssa-construction.pdf), Braun et al. 2013 | when to build a Phi | none stated |
| [Optimal and Heuristic GCM](barany-krall-2013-gcm-spilling.pdf), Barany & Krall 2013 | scheduling and register pressure | none stated |

## Type inference and flow analysis

| Paper | What Chalk takes from it | Reuse |
|---|---|---|
| [A Unified Approach to Global Program Optimization](kildall-1973-global-optimization.pdf), Kildall 1973 | the lattice walk, and why it ends | US government work |
| [Constant Propagation with Conditional Branches](wegman-zadeck-1985-constant-propagation.pdf), Wegman & Zadeck (1985 version; the docs cite 1991) | skipping arms that can't run | ACM notice |
| [Galois Connection and Widening/Narrowing](cousot-1992-widening-narrowing.pdf), Cousot & Cousot 1992 | when widening is needed | none stated |
| [Bidirectional Analyses](jaiswal-2018-bidirectional-analyses.pdf), Jaiswal et al. 2018 | facts flowing both ways | arXiv only |
| [Bidirectional Typing](dunfield-krishnaswami-2020-bidirectional-typing.pdf), Dunfield & Krishnaswami 2020 | how it differs from flow analysis | arXiv only |

## Parsing

| Paper | What Chalk takes from it | Reuse |
|---|---|---|
| [Practical Earley Parsing](../Aycock_JohnDaniel_PhD_2001.pdf), Aycock 2001 | the parser's optimisations | not checked |
| [Semiring Earley](../opedal-semiring-earley-acl2023.pdf), Opedal et al. 2023 | semirings on Earley items | not checked |
| [Semiring Parsing](goodman-1999-semiring-parsing.pdf), Goodman 1999 | one parser, many results | CC BY-NC-SA 3.0 |
| [Marpa](kegler-2023-marpa.pdf), Kegler 2023 | the Leo and Aycock-Horspool recogniser | CC BY-ND 3.0 US |

## Cited, not here

- Leo 1991; Earley 1970; Aycock & Horspool 2002
- Click, *Combining Analyses, Combining Optimizations* (thesis, 1995),
  <https://scholarship.rice.edu/handle/1911/96451>: the site refuses scripts
- Demange et al. 2018, <https://inria.hal.science/hal-01723236>, and HAL
  hal-03628646, <https://hal.science/hal-03628646>: a browser is needed
- Henglein, *Type Inference with Polymorphic Recursion*,
  <https://suif.stanford.edu/~brm/reading/p253-henglein.pdf>: the site's
  certificate is broken
- The type-system papers listed in `docs/architecture/perl-type-system-formal.md`
