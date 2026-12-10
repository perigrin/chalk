my $r = ['ab', 'cd']; my $k = $r; for my $e (@$r) { $r = ['zz']; $e =~ s/./X/ } print "[@$k][@$r]\n";
