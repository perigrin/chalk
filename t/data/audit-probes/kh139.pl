our $g = "aa"; my $i = 0; while ($i++ < 2) { my @l = ($g =~ s/a/b/); print scalar(@l), "[@l][$g]"; } print "|\n";
