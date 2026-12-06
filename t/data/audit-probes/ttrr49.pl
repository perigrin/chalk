my ($a, $b, @steps) = (1071, 462); while ($b) { push @steps, "$a,$b"; ($a, $b) = ($b, $a % $b) } print "$a @steps\n";
