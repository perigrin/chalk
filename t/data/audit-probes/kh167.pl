open my $fh, '<', \"abcdef" or die; my $b = 'v'; for my $i (1, 2) { read($fh, $b, 2); print "[$b]" } print "[$b]\n";
