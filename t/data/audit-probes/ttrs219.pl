my $x = 1; my $y = 5; my @m = map { $_ . "m" } (($y, $x) = "7,8" =~ /(\d),(\d)/); print "@m\n";
