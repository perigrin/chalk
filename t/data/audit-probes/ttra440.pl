my $x = 1; sub c { $x = 9; "c" } my @t = do { $x, c() }; print "@t\n";
