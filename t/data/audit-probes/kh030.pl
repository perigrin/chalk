our $g = "abc"; my $c = 1; if ($c) { my $n = ($g =~ tr/a-c/A-C/); print "[$n$g]"; } print "|\n";
