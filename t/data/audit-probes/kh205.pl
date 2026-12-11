my $s = "abc"; my $c = 1; if ($c) { vec($s, 2, 8) = 88 } print "[$s]\n";
