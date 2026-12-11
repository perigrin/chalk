my @a = ('b', 'a'); my @s = sort { map { $_ .= '.' unless /\./ } $a; $a cmp $b } @a; print "[@a][@s]\n";
