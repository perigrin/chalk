use v5.38; use experimental 'class'; class P { field $n = 'a'; method inc { $n =~ tr/a/b/ } method n { $n } } my $o = P->new; for (1 .. 2) { $o->inc; print $o->n, ' ' } print "\n";
