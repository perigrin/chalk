my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } my ($p, $q) = ($1, c()); print $p // "u", "\n";
