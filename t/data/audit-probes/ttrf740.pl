my $x = [1, 2]; sub g { undef $x; join ",", map { $_ // "u" } @_ } print g($x), "\n";
