our $g = "ab"; my $i = 0; while ($i++ < 2) { print join(",", $g, $g =~ s/a/b/r), ";"; } print "|\n";
