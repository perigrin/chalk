my @a = ('b', 'a'); my @s = reverse sort { $a .= '.'; $a cmp $b } @a; print "[@a][@s]\n";
