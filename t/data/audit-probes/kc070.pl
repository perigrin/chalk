my ($x, $y) = (1, 2); my @r = \($x, $y); $$_++ for @r; print "$x $y\n";
