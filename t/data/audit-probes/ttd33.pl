use v5.38; use experimental 'class'; class P { field $x = 1; method cl { sub { $x++ } } method x { $x } } my $o = P->new; my $c = $o->cl; $c->(); $c->(); say $o->x;
