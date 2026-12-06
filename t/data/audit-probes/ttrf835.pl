my $x = 1; sub g { if ($x) { undef $x }; join ",", map { $_ // "u" } @_ } print g($x), "\n";
