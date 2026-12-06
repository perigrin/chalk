my @a = (3, 1, 2); my @s = (sort { $a <=> $b } @a)[0, 1]; print "@s\n";
