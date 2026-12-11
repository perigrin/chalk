our $g = "ab"; my $c = 1; if ($c) { print join(",", $g, $g =~ s/a/b/r), ";"; } print "|\n";
