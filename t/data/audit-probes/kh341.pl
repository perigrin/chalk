my @a = ('b', 'a'); my @s = sort { vec($a, 0, 8) = 66 if $a eq 'b'; $a cmp $b } @a; print "[@a][@s]\n";
