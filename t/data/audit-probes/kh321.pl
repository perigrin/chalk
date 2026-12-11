my @a = ('b', 'a'); my @s = sort { for ($a) { s/$/./ unless /\./ } $a cmp $b } @a; print "[@a][@s]\n";
