use v5.38; use experimental 'class'; class P { my @all; ADJUST { push @all, $self } sub n { scalar @all } } P->new for 1..3; say P::n();
