sub none { return } my $ok = (my ($p, $q) = none()); print "[$ok]\n"; my $c = (my @a = none()); print "[$c]\n"; print "f\n" unless (my ($z) = none());
