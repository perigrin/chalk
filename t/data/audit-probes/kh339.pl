my @a = ('b', 'a'); my @s = sort { $a =~ y/b/B/; $a cmp $b } @a; print "[@a][@s]\n";
