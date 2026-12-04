my ($a, $b); my $c = (($a, $b) = ()); print "[$c]\n"; my $d = (($a, $b) = (1)); print "[$d]", defined $b ? "d" : "u", "\n"; my $e = (($a) = (1, 2, 3)); print "[$e]\n";
