our $g = "ab"; my $c = 1; if ($c) { for my $i (1, 2) { print join(",", $g, $g =~ s/a/b/r), ";"; } } print "|\n";
