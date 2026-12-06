my @s = sort { $a <=> $b } @{[3, 1, 2]}; my $r = [sort { $a <=> $b } 3, 1, 2]; print "@s @$r\n";
