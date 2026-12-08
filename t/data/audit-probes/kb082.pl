my $n = 10; my $c = 0; until ($n <= 1) { $n = $n % 2 ? 3 * $n + 1 : $n / 2; $c++ } print "$c\n";
