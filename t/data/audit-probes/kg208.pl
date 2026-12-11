our $g = "xx"; my $i = 0; while ($i++ < 1) { my @l = ($g =~ s/x/y/r); print scalar(@l), "[@l]"; } print "|\n";
