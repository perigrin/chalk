use v5.38; use experimental 'class'; my $cb; class P { field $x :param; ADJUST { $cb = sub { $x } } } P->new(x => 7); say $cb->();
