my $x = "a"; sub c { $x = 9; "c" } my ($p, $q) = (local $_ = $x, c()); print $p // "u", "\n";
