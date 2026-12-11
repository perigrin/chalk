our $g = "aa"; my $c = 1; if ($c) { my @l = ($g =~ tr/a/b/r, "z"); print scalar(@l), "[@l]"; } print "|\n";
