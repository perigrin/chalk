our $g = "aa"; my @l = ($g =~ tr/a/b/r, "z"); print scalar(@l), "[@l]"; print "|\n";
