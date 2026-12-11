package A; sub hi { "A" } package B; sub hi { "B" } package C; package main; @C::ISA = ('A'); print C->hi; @C::ISA = ('B'); print C->hi, "\n";
