sub c1 { my $x = shift; return $x ? ("t", "u") : () } my @a = (c1(0), c1(1), c1(0)); print scalar(@a), "\n";
