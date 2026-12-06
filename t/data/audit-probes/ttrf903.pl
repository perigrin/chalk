my $x = 1; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { undef $x if @_ > 0 } print g($x), "\n";
