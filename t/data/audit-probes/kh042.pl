our $g = "abc"; my @o = map { my @l = ($g =~ tr/a/b/r); print scalar(@l), "[@l][$g]"; 0 } 1, 2; print "|\n";
