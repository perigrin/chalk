my @s = sort { substr($a, 1) <=> substr($b, 1) } qw(a3 b1 c2); print "@s\n";
