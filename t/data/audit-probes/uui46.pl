my @r; my $j = "o"; for $j (1..3) { push @r, \$j; last if $j == 2 } print "$j${$r[0]}${$r[1]}\n";
