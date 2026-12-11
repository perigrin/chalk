our $g = "aa"; my $c = 1; if ($c) { my @l = ($g =~ s/a/b/); print scalar(@l), "[@l][$g]"; } print "|\n";
