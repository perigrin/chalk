my $x = "a"; sub c { $x = 9; "c" } my ($p, $q) = ($x . "", c()); print $p // "u", "\n";
