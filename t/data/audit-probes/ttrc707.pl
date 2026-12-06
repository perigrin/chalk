my $x = "a"; sub c { $x = "z"; "c" } my ($p, $q) = (sprintf("%s", $x), c()); print $p // "u", "\n";
