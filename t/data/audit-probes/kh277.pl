our $g = "aa"; my $c = 0; if ($c) { $g = "zz" } else { $g = "qq" } my $n = ($g =~ tr/q/Q/); print "[$n$g]|\n";
