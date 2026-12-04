my $x = 1; my $r = \$x; my $rr = \$r; my $r2 = $$rr; print $r == $r2 ? "same" : "diff", $$rr == \$x ? "same" : "diff", \$r == $rr ? "same" : "diff", "\n";
