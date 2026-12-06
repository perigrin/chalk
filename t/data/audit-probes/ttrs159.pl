my $x = 1; sub c { $x = 9; "c" } my @l = ($x) x 2, c(); print "@l\n";
