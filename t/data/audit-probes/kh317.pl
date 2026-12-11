my @a = ('b', 'a'); my @s = sort { $::a .= '.'; $::a cmp $::b } @a; print "[@a][@s]\n";
