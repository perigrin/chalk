my $x = 1; sub c { $x = 9; "c" } my $s = do { $x } . "," . c(); print "$s\n";
