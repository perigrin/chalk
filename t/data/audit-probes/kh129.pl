our $g = "ab"; for my $i (1, 2) { print join(",", $g, $g =~ s/a/b/r), ";"; } print "|\n";
