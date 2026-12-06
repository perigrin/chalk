my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } my $t = [$&, c()]; print join(",", map { $_ // "u" } @$t), "\n";
