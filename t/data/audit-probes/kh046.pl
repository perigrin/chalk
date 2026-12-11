our $g = "abc"; my $c = 1; for my $i (1, 2) { if ($c) { my @l = ($g =~ tr/a//); print scalar(@l), "[@l]"; } } print "|\n";
