sub l { (3, 1, 2) } my @s = map { $_ } sort { $a <=> $b } l(); print "@s\n";
