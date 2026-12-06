my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } my ($p, $q) = ($&, c()); print $p // "u", "\n";
