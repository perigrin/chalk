my @m; for my $i (0 .. 2) { for my $j (0 .. 2) { $m[$i][$j] = $i * $j } } print join(';', map { "@$_" } @m), "\n";
