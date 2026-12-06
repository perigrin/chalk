my $x = "a"; sub c { $x = "z"; "c" } my ($p, $q) = (uc $x, c()); print $p // "u", "\n";
