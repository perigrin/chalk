our $g = "aa"; my $c = 1; if ($c) { for my $i (1, 2) { my @l = ($g =~ s/a/b/); print scalar(@l), "[@l][$g]"; } } print "|\n";
