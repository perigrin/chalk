my $x = 1; my $r = \$x; my $s = \$x; print $r == $s ? "same" : "diff", "\n";
