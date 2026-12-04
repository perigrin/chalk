my @a = (10, 9, 100); my @s = sort @a; print "@s\n"; my @n = sort { $a <=> $b } @a; print "@n\n";
