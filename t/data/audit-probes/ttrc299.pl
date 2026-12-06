my $x = "a"; sub c { $x = 9; "c" } my ($p, $q) = ((my $cp = $x), c()); print $p // "u", "\n";
