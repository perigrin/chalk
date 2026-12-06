my $x = "a"; sub c { $x = 9; "c" } my ($p, $q) = ($x x 1, c()); print $p // "u", "\n";
