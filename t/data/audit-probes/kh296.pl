our $g = "aa"; my $i = 0; do { $g =~ s/a/b/; print "[$g]"; } while ($i++ < 1); print "|\n";
