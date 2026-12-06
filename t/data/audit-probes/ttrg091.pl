my ($x, $y); my @r = \($x, $y); print $r[0] == \$x ? "same" : "diff", $r[1] == \$y ? "same" : "diff", "\n";
