my $x = 1; sub g { my $i = 0; while ($i++ < 1) { undef $x }; join ",", map { $_ // "u" } @_ } print g($x), "\n";
