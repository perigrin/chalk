my $x = "ab"; sub g { pos($x) = 1; join ",", map { $_ // "u" } @_ } print g($x), "\n";
