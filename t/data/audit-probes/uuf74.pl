my @a = (1, 2); my @b = (@a) x 2; $a[0] = 9; print "@b\n"; my $x = 1; my @c = ($x) x 2; $x = 5; print "@c\n"; my @d = ($x, $x + 1) x 2; print "@d\n";
