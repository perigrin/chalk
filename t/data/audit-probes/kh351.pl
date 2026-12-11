package A; sub hi { "A" } package B; sub hi { "B" } package C; our @ISA = ('A'); package main; print C->hi; unshift @C::ISA, 'B'; print C->hi, "\n";
