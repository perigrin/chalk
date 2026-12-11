my @a = ('b', 'a'); my @s = sort { $a .= '.' unless $a =~ /\./; $a cmp $b } @a; print "[@a][@s]\n";
