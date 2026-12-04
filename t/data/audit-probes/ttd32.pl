use v5.38; use experimental 'class'; class P { field $x = 1; method inc { $x++; $self } method x { $x } } my $o = P->new; my $p = P->new; $o->inc->inc; say $o->x, $p->x;
