use v5.38; use experimental 'class'; my $c = 0; class P { method inc { $c++ } } P->new->inc; P->new->inc; say $c;
