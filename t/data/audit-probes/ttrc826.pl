my $x = "a"; my @w = (\$x); sub c { $x = 9; "c" } my ($p, $q) = (${$w[0]}, c()); print $p // "u", "\n";
