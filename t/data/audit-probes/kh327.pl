my @a = ('b', 'a'); my @s = sort { ($a) = ('z') if $a eq 'b'; $a cmp $b } @a; print "[@a][@s]\n";
