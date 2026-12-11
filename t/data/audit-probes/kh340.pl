my @a = ('b', 'a'); my @s = sort { $a =~ tr/b/B/r cmp $b } @a; print "[@a][@s]\n";
