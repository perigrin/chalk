my $x = 5; sub c { $x = 0; "c" } my @l = (abs($x), int($x), -$x, !$x, c()); print "@l\n";
