our $g = "abc"; my $i = 0; while ($i++ < 2) { my @l = ($g =~ tr/a//); print scalar(@l), "[@l]"; } print "|\n";
