my @q = (1, 2); my $t = ""; while (my ($x) = splice(@q, 0, 1)) { $t .= $x } print "$t\n"; my @r = (1, 2, 3); while ((my ($a, $b) = splice(@r, 0, 2))) { $t .= "[$a" . ($b // "u") . "]" } print "$t\n";
