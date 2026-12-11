my @a = (2, 1); my $n = 0; my @s = sort { $n++; $a <=> $b } @a; print "[@s][$n]\n";
