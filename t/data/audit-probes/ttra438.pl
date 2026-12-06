my $x = 1; sub c { $x = 9; "c" } my @t = ($x, c())[-1, 0]; print "@t\n";
