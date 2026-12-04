my ($a, $b) = (1, 2); for (1..3) { my $t = $a; $a = $b; $b = $t } print "$a$b\n";
