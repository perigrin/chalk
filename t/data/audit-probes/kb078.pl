my @s = (1); for (1 .. 4) { push @s, $s[-1] * 2 } print "@s\n";
