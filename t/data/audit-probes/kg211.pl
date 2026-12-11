our $g = "xx"; my @a = (1, 2); for my $i (@a) { my @l = ($g =~ s/x/y/gr, "z"); print scalar(@l), "[@l]"; } print "|\n";
