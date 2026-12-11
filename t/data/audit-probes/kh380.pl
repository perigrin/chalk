our $g = "aa"; my $c = 0; $c or $g = "zz"; $g =~ s/z/y/; print "[$g]\n";
