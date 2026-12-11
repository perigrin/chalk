my @a = (1, 2); my $x = 9; my @s = sort { my $t = sprintf("ab%n", $x); $a <=> $b } @a; print "[@s][$x]\n";
