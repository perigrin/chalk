use v5.38; use experimental 'class'; class P { field $n = 'a'; method inc { $n =~ s/$/a/ } method n { $n } } my $o = P->new; for (1 .. 3) { $o->inc; print $o->n, ' ' } print "\n";
