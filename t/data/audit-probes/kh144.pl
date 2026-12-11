our $g = "aa"; my $c = 1; for my $i (1, 2) { if ($c) { my @l = ($g =~ tr/a/b/r, "z"); print scalar(@l), "[@l]"; } } print "|\n";
