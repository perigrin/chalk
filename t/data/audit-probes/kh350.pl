package A; sub hi { "A" } package B; sub hi { "B" } package C; package main; for my $p ('A', 'B') { @C::ISA = ($p); print C->hi } print "\n";
