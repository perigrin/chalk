my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } my @l = ($1, c()); print join(",", map { $_ // "u" } @l), "\n";
