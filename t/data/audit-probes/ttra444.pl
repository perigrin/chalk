my $x = 1; sub c { $x = 9; "c" } my @t = ($x, "" . c()); print "@t\n";
