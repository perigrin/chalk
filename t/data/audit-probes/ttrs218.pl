my $x = 1; my $y = 5; sub two { (7, 8) } my @m = map { $_ . "m" } (($y, $x) = two()); print "@m\n";
