our $g = "aa"; my $r = \$g; $$r = "zz"; $g =~ s/z/y/; print "[$g]|\n";
