open my $fh, '<', \"ab\ncd\n" or die; my $b = 'v'; while (read($fh, $b, 2)) { print "[$b]" } print "[$b]\n";
