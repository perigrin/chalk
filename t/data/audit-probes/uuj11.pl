use v5.38; use experimental 'class'; class P { my @all; ADJUST { push @all, $self } sub count { scalar @all } } P->new for 1..2; say P::count();
