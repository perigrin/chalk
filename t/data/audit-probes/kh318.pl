my @a = ('b', 'a'); my @s = sort { $main::b =~ s/$/./; $main::a cmp $main::b } @a; print "[@a][@s]\n";
