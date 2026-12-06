my $x = 1; sub c { $x = 9; "c" } my @t = map { $_ } ($x, c()); print "@t\n";
