my $x = "ab"; sub g { $x = "zz"; join ",", map { $_ // "u" } @_ } print g(substr($x, 0, 1)), "\n";
