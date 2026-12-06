my %h = (a => 3, b => 1, c => 2); for my $k (sort { $h{$a} <=> $h{$b} } keys %h) { print "$k=$h{$k};" } print "\n";
