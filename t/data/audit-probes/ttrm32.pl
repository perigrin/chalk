my @a = (3, 1, 2); my @s = sort { $a <=> $b } map { $_ * 2 } @a; print "@s\n";
