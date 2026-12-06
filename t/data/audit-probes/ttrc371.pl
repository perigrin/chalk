my $x = "a"; sub c { $x = "zz"; "c" } my ($p, $q) = (substr($x, 0), c()); print $p // "u", "\n";
