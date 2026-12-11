our $g = "aa"; my $r = \$g; for my $i (1, 2) { $$r =~ s/a/b/; print "[$g]" } print "\n";
