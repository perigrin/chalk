my $x = 1; my $r = \$x; my $rr = \$r; print $$rr == \$x ? "same" : "diff", "\n";
