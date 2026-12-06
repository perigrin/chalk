my $x = "ab"; sub g { substr($x, 0, 1) = "z"; join ",", map { $_ // "u" } @_ } print g($x), "\n";
