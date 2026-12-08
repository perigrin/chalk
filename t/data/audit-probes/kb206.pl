my @a = sort (10, 9, 100); my @b = sort { $a <=> $b } (10, 9, 100); print "@a|@b\n";
