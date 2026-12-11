our $g = "abc"; my @o = map { my @l = ($g =~ tr/a//); print scalar(@l), "[@l]"; 0 } 1, 2; print "|\n";
