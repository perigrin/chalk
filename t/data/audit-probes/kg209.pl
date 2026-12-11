my $s = "xx"; for my $i (1) { my @l = ((my $t = $s) =~ s/x/y/r); print scalar(@l), "[@l]"; } print "|\n";
