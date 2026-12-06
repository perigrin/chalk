sub reduce_(&@) { my $c = shift; my $acc = shift; for my $v (@_) { local ($a, $b) = ($acc, $v); $acc = $c->() } $acc } print reduce_ { $a + $b } 1 .. 5; print "\n";
