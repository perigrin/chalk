sub l { my @r = (3, 1, 2); @r } my @s = sort { $a <=> $b } l(); print "@s\n";
