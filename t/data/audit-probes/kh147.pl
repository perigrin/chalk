our $g = "aa"; my @o = map { my @l = ($g =~ tr/a/b/r, "z"); print scalar(@l), "[@l]"; 0 } 1, 2; print "|\n";
