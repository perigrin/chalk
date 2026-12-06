my $n = 600851475143; my $f = 2; my @fs; while ($n > 1) { if ($n % $f == 0) { push @fs, $f; $n /= $f } else { $f++ } } print "@fs\n";
