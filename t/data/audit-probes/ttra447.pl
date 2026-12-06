my $x = 1; sub c { $x = 9; "c" } my @t = ($x, (1 ? c() : 0)); print "@t\n";
