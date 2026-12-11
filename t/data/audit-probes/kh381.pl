our $g = "aa"; my $c = 1; my $r = $c ? ($g = "zz") : 0; $g =~ s/z/y/; print "[$g]\n";
