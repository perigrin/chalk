use v5.38; use experimental 'class'; my @o; class P { field $x :param; method x { $x } ADJUST { push @o, $self } } P->new(x => $_) for 1..2; say join ",", map { $_->x } @o;
