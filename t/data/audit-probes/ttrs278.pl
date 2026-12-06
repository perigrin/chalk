sub l { (3, 1, 2) } my @s = sort { $a <=> $b } grep { 1 } l(); print "@s\n";
