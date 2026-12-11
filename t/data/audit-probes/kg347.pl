my @a = ('b', 'a'); my @s = sort { $b =~ s/$/./; $a cmp $b } @a; print "[@a][@s]\n";
