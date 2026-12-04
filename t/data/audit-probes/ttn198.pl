my $x = 1; my $r1 = \$x; my $r2 = \$x; my $y = 1; my $r3 = \$y; print $r1 == $r2 ? "same" : "diff", $r1 == $r3 ? "same" : "diff", \$x == \$x ? "same" : "diff", "\n";
