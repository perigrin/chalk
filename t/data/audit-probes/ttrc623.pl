my $x = 1; sub c { $x = 9; "c" } my ($p, $q) = ($x += 0, c()); print $p // "u", "\n";
