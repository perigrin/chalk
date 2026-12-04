use v5.38; use experimental 'class'; my $n = 0; class P { method bump { $n++; $self } } P->new->bump->bump; say $n;
