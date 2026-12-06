sub collatz { my $n = shift; my $s = 0; while ($n != 1) { $n = $n % 2 ? 3 * $n + 1 : $n / 2; $s++ } $s } print join(",", map { collatz($_) } 1, 6, 7, 27), "\n";
