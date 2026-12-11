package A; sub hi { "A" } package C; our @ISA = ('A'); package main; print C->hi; { no warnings 'redefine'; *A::hi = sub { "A2" } } print C->hi, "\n";
