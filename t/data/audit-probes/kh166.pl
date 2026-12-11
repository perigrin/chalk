open my $fh, '<', \"abcdef" or die; my $b = 'v'; my $c = 1; if ($c) { read($fh, $b, 2) } print "[$b]\n";
