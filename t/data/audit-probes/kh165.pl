open my $fh, '<', \"abcdef" or die; our $g = 'v'; for my $i (1, 2) { read($fh, $g, 2); print "[$g]" } print "\n";
