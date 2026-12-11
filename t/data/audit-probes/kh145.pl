our $g = "aa"; my $c = 1; if ($c) { for my $i (1, 2) { my @l = ($g =~ tr/a/b/r, "z"); print scalar(@l), "[@l]"; } } print "|\n";
