my @a = ('b', 'a'); my @s = sort { my $t = $a; $t .= '.'; $t cmp $b } @a; print "[@a][@s]\n";
