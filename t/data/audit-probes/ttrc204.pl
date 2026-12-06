my $x = "a"; my $k = 1; sub c { $x = 9; "c" } my ($p, $q) = ($k ? $x : "d", c()); print $p // "u", "\n";
