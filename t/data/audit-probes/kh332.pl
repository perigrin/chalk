my @a = ('b', 'a'); my @s = sort { undef $a if $a eq 'q'; $a cmp $b } @a; print "[@a][@s]\n";
