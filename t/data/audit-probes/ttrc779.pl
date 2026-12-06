my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } my @l = ($&, c()); print join(",", map { $_ // "u" } @l), "\n";
