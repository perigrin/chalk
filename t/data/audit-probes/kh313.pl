sub reduce(&@) { my $c = shift; my $acc = shift; for my $x (@_) { local ($::a, $::b) = ($acc, $x); $acc = $c->() } return $acc } my $s = reduce { $::a . $::b } 'a', 'b', 'c'; print "[$s]\n";
