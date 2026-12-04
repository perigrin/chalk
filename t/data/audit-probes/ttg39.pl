my $n = 10; my $s = 0; $s += $_ for 1..$n; my $p = 1; $p *= $_ for 1..$n; print "$s $p ", $s / $n, " ", $p / 7, "\n";
