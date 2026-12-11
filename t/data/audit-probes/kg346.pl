my @a = (2, 1); my @s = sort { $a++; $a <=> $b } @a; print "[@a][@s]\n";
