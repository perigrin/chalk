my $x = 1; sub c { $x = 9; "c" } my @t = ($x, map { c() } 1); print "@t\n";
