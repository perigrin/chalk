our ($a, $b); sub reduce(&@) { my $c = shift; local $a = shift; for (@_) { local $b = $_; $a = $c->() } return $a } my $s = reduce { $a + $b } 1, 2, 3; print "[$s]\n";
