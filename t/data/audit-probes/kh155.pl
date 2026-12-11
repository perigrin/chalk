open my $fh, '<', \"abcdef" or die; my $b = "x"; print "[$b]"; read($fh, $b, 2); print "[$b]\n";
