my $x = "a"; sub c { $x = "z"; "c" } my ($p, $q) = (join("", $x), c()); print $p // "u", "\n";
