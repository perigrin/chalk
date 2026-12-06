my $x = "a"; sub c { $x = 9; "c" } my ($p, $q) = (substr($x, 0, 1), c()); print $p // "u", "\n";
