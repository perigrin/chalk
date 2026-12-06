my $x = 1; my $y = 5; my @s = (7, 8); my @m = map { $_ . "m" } (($y, $x) = @s); print "@m\n";
