use v5.38; use experimental 'class'; class P { field $n = 'a'; method inc { $n .= 'z'; return $n } } my $o = P->new; my @r = map { $o->inc } 1 .. 2; print "@r\n";
