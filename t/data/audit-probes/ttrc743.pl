my $x = "a b"; sub c { $x = "z"; "c" } my ($p, $q) = (split(/ /, $x), c()); print $p // "u", "\n";
