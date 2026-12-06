my $x = 1; sub c { $x = 9; "c" } my @t = (1 ? ($x, c()) : ()); print "@t\n";
