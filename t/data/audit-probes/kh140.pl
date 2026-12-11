our $g = "aa"; my @o = map { my @l = ($g =~ s/a/b/); print scalar(@l), "[@l][$g]"; 0 } 1, 2; print "|\n";
