my @a = ('b', 'a'); @a = sort { $a .= '.'; $a cmp $b } @a; print "[@a]\n";
