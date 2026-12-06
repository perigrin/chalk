my $x = "a"; sub c { $x = 9; "c" } my ($p, $q) = (($x)[0], c()); print $p // "u", "\n";
