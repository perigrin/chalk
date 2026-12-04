use v5.38; use experimental 'class'; my @made; class P { field $x :param; ADJUST { push @made, $x } } P->new(x => $_) for 1..2; say "@made";
