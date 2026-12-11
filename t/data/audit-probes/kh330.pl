my @a = ('b', 'a'); my @s = sort { local $_ = $a; s/b/B/; $a cmp $b } @a; print "[@a][@s]\n";
