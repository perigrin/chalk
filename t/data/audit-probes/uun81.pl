my @x = (1); for my $n (scalar(@x)) { push @x, 9; print $n } print "\n"; for my $n ($#x) { push @x, 9; print $n } print "\n";
