my @a = (3, 1, 2); $_ .= 'z' for sort { $a <=> $b } @a; print "@a\n";
