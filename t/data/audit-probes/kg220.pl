our $g = "xx"; for my $i (1) { my %h = ($g =~ s/x/y/r, 1); print join(",", map { "$_=$h{$_}" } sort keys %h); } print "|\n";
