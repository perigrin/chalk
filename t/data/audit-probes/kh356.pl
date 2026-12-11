package A; sub hi { "A" } package B; sub hi { "B" } package C; package main; my $c = 1; if ($c) { push @C::ISA, 'B' } print C->hi, "\n";
