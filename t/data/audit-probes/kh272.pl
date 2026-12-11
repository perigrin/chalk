our $g = "aa"; my $r = \$g; for my $i (1, 2) { $$r .= "!"; $g =~ s/a/b/; print "[$g]"; } print "|\n";
