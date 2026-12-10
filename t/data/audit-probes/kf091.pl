my $r = ['ab', 'cd']; for my $e (reverse @$r) { $e =~ s/./X/; print "[$e]" } print "[@$r]\n";
