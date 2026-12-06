my $x = "a"; my $k = 1; sub c { $x = 9; "c" } my $s = ($k ? $x : "d") . c(); print "$s\n";
