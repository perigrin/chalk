our $g = "abc"; my $c = 1; if ($c) { my @l = ($g =~ tr/a//); print scalar(@l), "[@l]"; } print "|\n";
