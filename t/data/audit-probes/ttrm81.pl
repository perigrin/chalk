my @v = sort { my @x = split /\./, $a; my @y = split /\./, $b; $x[0] <=> $y[0] || $x[1] <=> $y[1] } qw(1.10 1.9 0.5 1.2); print "@v\n";
