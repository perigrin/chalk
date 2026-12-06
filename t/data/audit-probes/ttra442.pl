my $x = 1; sub c { $x = 9; "c" } my @t = ($x, scalar(c())); print "@t\n";
