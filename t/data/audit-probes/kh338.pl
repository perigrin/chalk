my @a = ('b', 'a'); my @s = sort { $_[0] .= '' if 0; $a cmp $b } @a; print "[@a][@s]\n";
