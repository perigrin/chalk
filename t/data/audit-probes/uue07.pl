my ($a, $b, $c) = (1, 2, 3); for (1..4) { ($a, $b, $c) = ($c, $a, $b) } print "$a$b$c\n";
