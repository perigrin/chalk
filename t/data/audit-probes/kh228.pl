my %h = (a => 1); for my $p (1, 2) { my ($k) = each %h; print "[", $k // 'u', "]"; keys %h } print "\n";
