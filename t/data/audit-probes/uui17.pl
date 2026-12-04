my $s = "x=1"; my $ok = (my ($p) = $s =~ /(z)/); print "[$ok]\n"; my $c = (my @m = $s =~ /(z)/); print "[$c]\n";
