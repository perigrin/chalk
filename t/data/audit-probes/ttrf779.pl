my $x = {k => 1}; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { undef $x->{k} } print g($x->{k}), "\n";
