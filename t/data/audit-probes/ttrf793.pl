my $x = {k => [1]}; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $x->{k}[0] = 9 } print g($x->{k}[0]), "\n";
