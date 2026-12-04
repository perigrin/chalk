sub two { return (1, 2) } my $ok = (my ($p) = two()); print "[$ok]\n"; my $c = (my ($a, $b, $d) = two()); print "[$c]\n";
