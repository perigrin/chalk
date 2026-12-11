our $g = "aa"; $g =~ s/a/z/; print "[$g]"; my $n = ($g =~ tr/z/y/); print "[$n$g]\n";
