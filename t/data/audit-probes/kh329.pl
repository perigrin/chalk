my @a = ('b', 'a'); my @s = sort { $_ .= '.' for grep { !/\./ } $a; $a cmp $b } @a; print "[@a][@s]\n";
