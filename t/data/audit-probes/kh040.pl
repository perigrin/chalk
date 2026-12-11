our $g = "abc"; my $c = 1; if ($c) { for my $i (1, 2) { my @l = ($g =~ tr/a/b/r); print scalar(@l), "[@l][$g]"; } } print "|\n";
