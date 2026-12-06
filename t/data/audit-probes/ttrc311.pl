my $x = "a"; my $cp; sub c { $cp = 9; "c" } my ($p, $q) = (($cp = $x), c()); print $p // "u", "\n";
