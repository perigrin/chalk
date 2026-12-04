my $n = 2; my @g = map { [(0) x $n] } 1..$n; $g[0][0] = 1; $g[1][1] = 2; print join(";", map { join ",", @$_ } @g), "\n";
