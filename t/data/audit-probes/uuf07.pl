use v5.38; use experimental 'class'; class C { field $c = 0; method inc { $c++; $self } method c { $c } } my $o = C->new; $o->inc->inc; my $p = C->new; $p->inc; say $o->c, $p->c;
