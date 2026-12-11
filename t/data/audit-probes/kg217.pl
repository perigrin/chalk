$main::g = "xx"; for my $i (1) { my @l = ($main::g =~ s/x/y/r); print scalar(@l), "[@l]"; } print "|\n";
