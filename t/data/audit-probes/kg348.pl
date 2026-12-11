my @a = ('b', 'a'); my @s = sort { my $r = $a cmp $b; $a = 'z'; $r } @a; print "[@a][@s]\n";
