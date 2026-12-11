my @a = ('bz', 'a'); my @s = sort { $a =~ s/z/Z/; $a cmp $b } @a; print "[@a][@s]\n";
