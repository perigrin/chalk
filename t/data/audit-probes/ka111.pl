my @x = sort { $b <=> $a || $a cmp $b } qw(2 10 1 2); print "@x\n";
