my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } my $t = [$1, c()]; print join(",", map { $_ // "u" } @$t), "\n";
