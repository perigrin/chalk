# LLVM Builder: the Count Before the Redesign

The baseline of [the plan](2026-12-31-llvm-builder-stages-0-and-1.md)'s Task 1, for the [stage 1 result](2026-12-31-llvm-builder-stage-1-result.md) to be read beside.

**It is a partial count.** Rhei stopped while the types are settled, before `value`, so it says nothing of lowering itself.

| | |
|---|---|
| Chalk | 639f840b (`lib/` as at 2a6b0826) |
| perl5-rhei | 43e7536 |
| Program | `tools/count/drive-old.pl` |
| Machine | 4 cores, nothing else running |

| | first run | second run |
|---|---|---|
| Rhei stopped after | 36.5 s | 41.0 s |
| at | `&of`, "holds variables that were there before the program ran" | the same |
| all calls looked at | 11028 | 11406 |
| calls of the builder's own subs | 205 | 205 |
| ... overlap | 41% | 41% |
| ... tested | 81% | 81% |
| ... either | 81% | 81% |

An earlier run, at 1195080c, took 54 s and saw 207 calls (41%, 80%, 81%): the stop is at a limit of time, so it moves a little.

Largest group of subs that call each other (`groups.pl`, a scan of the text that takes any `->name` as a call and merges subs of one name): **143 of 356**. Following only `$b->` and `$self->` gives the 102 of the design.

## The first run, by sub

```
calls to subs that match (?^u:^Chalk::Target::LLVM::(Builder|Lower))     calls overlap  tested  either
ALL OF THEM                                                        205     41%     81%     81%
Chalk::Target::LLVM::Builder::type_of                               25    100%    100%    100%
Chalk::Target::LLVM::Builder::_settle                               24    100%    100%    100%
Chalk::Target::LLVM::Builder::num_operands                          20    100%    100%    100%
Chalk::Target::LLVM::Builder::out                                   17      0%      0%      0%
Chalk::Target::LLVM::Builder::_type_rule                            12    100%    100%    100%
Chalk::Target::LLVM::Builder::_not_whole_constant                    7      0%    100%    100%
Chalk::Target::LLVM::Builder::_splices_for_one                       7      0%    100%    100%
Chalk::Target::LLVM::Builder::_all_nodes                             6      0%    100%    100%
Chalk::Target::LLVM::Builder::_list_nodes                            6      0%    100%    100%
Chalk::Target::LLVM::Builder::_glob_name                             5      0%    100%    100%
Chalk::Target::LLVM::Builder::_glob_of                               5      0%    100%    100%
Chalk::Target::LLVM::Builder::_integer_op                            5      0%    100%    100%
Chalk::Target::LLVM::Builder::_is_boxed_scalar                       5      0%    100%    100%
Chalk::Target::LLVM::Builder::_is_list                               5      0%    100%    100%
Chalk::Target::LLVM::Builder::_is_utf8_constant                      5      0%    100%    100%
Chalk::Target::LLVM::Builder::_uv_constant                           5      0%    100%    100%
Chalk::Target::LLVM::Builder::arith_type                             5      0%    100%    100%
Chalk::Target::LLVM::Builder::builtin_type                           5      0%    100%    100%
Chalk::Target::LLVM::Builder::print_to_handle                        5      0%    100%    100%
Chalk::Target::LLVM::Builder::selects                                5      0%      0%      0%
Chalk::Target::LLVM::Builder::uv_digits                              5      0%      0%      0%
Chalk::Target::LLVM::Builder::emit                                   4     25%      0%     25%
Chalk::Target::LLVM::Builder::_list_rule                             2      0%    100%    100%
Chalk::Target::LLVM::Builder::_refs_each_item                        2      0%    100%    100%
Chalk::Target::LLVM::Builder::_unpacks_one_value                     2      0%    100%    100%
Chalk::Target::LLVM::Builder::Args::__ANON__                         1      0%      0%      0%
Chalk::Target::LLVM::Builder::Unread::__ANON__                       1      0%      0%      0%
Chalk::Target::LLVM::Builder::_with_unread                           1      0%      0%      0%
Chalk::Target::LLVM::Builder::as                                     1    100%    100%    100%
Chalk::Target::LLVM::Builder::build                                  1      0%    100%    100%
Chalk::Target::LLVM::Builder::eval_regions_at                        1      0%      0%      0%
Chalk::Target::LLVM::Builder::find_unversioned                       1      0%      0%      0%
Chalk::Target::LLVM::Builder::global_named                           1      0%      0%      0%
Chalk::Target::LLVM::Builder::new_block                              1      0%      0%      0%
Chalk::Target::LLVM::Builder::schedule                               1      0%      0%      0%
Chalk::Target::LLVM::Builder::settle_types                           1    100%    100%    100%
```
