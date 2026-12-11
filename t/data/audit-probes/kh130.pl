our $g = "ab"; my $c = 1; for my $i (1, 2) { if ($c) { print join(",", $g, $g =~ s/a/b/r), ";"; } } print "|\n";
