our $g = "aa"; sub f { $g .= "z" } for my $i (1, 2) { f(); my $n = ($g =~ tr/z//); print "[$n]" } print "\n";
