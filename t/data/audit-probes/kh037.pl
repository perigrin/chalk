our $g = "abc"; my $c = 1; if ($c) { my @l = ($g =~ tr/a/b/r); print scalar(@l), "[@l][$g]"; } print "|\n";
