our $g = "ab"; my @o = map { print join(",", $g, $g =~ s/a/b/r), ";"; 0 } 1, 2; print "|\n";
