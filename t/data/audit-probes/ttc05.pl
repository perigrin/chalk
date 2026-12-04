sub c1 { my $x = shift; while ($x > 0) { return "w" if $x == 2; $x-- } () } my @a = (c1(3), c1(1)); print scalar(@a), "\n";
