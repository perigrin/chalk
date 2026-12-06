my $x = 1; my $y = 5; my @m = map { $_ . "m" } (($y, $x) = split(/,/, "7,8")); print "@m\n";
