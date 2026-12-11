my @a = ('b', 'a'); sub byx { $a .= '.'; $a cmp $b } my @s = sort byx @a; print "[@a][@s]\n";
