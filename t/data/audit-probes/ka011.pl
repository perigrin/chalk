my @x = (5, 3, 8, 1); my @y = grep { $_ > 2 } sort { $a <=> $b } @x; print "@y\n";
