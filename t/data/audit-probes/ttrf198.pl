my $x = 1; sub g { $x ||= 9; $x &&= 8; join ",", map { $_ // "u" } @_ } print g($x), "\n";
