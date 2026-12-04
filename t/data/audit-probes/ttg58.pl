my ($a, $b) = (48, 18); ($a, $b) = ($b, $a % $b) while $b; print "$a\n";
