our $g = "abc"; my $i = 0; while ($i++ < 2) { my @l = ($g =~ tr/a/b/r); print scalar(@l), "[@l][$g]"; } print "|\n";
