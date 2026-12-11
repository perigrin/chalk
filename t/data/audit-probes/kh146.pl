our $g = "aa"; my $i = 0; while ($i++ < 2) { my @l = ($g =~ tr/a/b/r, "z"); print scalar(@l), "[@l]"; } print "|\n";
