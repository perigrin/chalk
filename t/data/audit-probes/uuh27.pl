use v5.38; my ($a, $b, $c) = (1, 5, 3); say $a < $b < $c ? "y" : "n", $a < $c < $b ? "y" : "n", $a <= $a <= $a ? "y" : "n", $c > $a < $b ? "y" : "n";
