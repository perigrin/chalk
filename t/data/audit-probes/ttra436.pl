my $x = 1; sub c { $x = 9; "c" } my @t = (($x, c())[0, 1]); print "@t\n";
