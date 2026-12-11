our $g = "aa"; my $c = 1; $g = "zz" if $c; print "[$g]"; $g =~ s/z/y/; print "[$g]\n";
