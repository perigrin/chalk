our $g = "abc"; for my $i (1, 2) { my @l = ($g =~ tr/a//); print scalar(@l), "[@l]"; } print "|\n";
