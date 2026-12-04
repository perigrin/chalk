my $x = "a"; sub g { $x = "zz"; join ",", map { $_ // "u" } @_ } print g(substr($x, 0)), "\n";
