use v5.38; use experimental 'class'; class P { field $n = 0; method inc { $n++ } method n { $n } } my $o = P->new; for my $i (1 .. 3) { $o->inc; print $o->n } print "\n";
