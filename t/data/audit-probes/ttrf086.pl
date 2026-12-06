my $x = "ab"; sub g { chop $x; join ",", map { $_ // "u" } @_ } print g($x), "\n";
