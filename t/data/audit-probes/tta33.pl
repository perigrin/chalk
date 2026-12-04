use v5.38; my ($a, $b, $c, $d) = (1, 2, 3, 4); say $a < $b < $c < $d ? "y" : "n", $a < $b < $d < $c ? "y" : "n", $a < $b <= $b < $d ? "y" : "n";
