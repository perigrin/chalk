my @a = ('b', 'a'); my $n = 0; my @s = sort { $n++; $a cmp $b } @a; print "[@s][$n]\n";
