my $x = "a"; sub c { $x = "z"; "c" } my ($p, $q) = (reverse($x), c()); print $p // "u", "\n";
