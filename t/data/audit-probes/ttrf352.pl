my $x = 1; sub g { sub { $x = 9 }->(); join ",", map { $_ // "u" } @_ } print g($x), "\n";
