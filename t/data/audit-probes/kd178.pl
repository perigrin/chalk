my @m; for my $i (0 .. 2) { $m[$i][$_] = $i * $_ for 0 .. 2 } print join(';', map { "@$_" } @m), "\n";
