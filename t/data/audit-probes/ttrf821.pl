my $x = 1; sub g { eval { $x = 9; die "d\n" }; join ",", map { $_ // "u" } @_ } print g($x), "\n";
