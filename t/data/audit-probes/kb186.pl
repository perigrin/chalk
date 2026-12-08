my ($x, $y) = (1, 2); my @r = (\$x, \$y); ($x, $y) = ($y, $x); print "$x $y ${$r[0]}\n";
