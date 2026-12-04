my $n = 4; my @sieve = (1) x ($n + 1); @sieve[0, 1] = (0, 0); for my $i (2..$n) { next unless $sieve[$i]; for (my $j = $i * $i; $j <= $n; $j += $i) { $sieve[$j] = 0 } } print "@sieve\n";
