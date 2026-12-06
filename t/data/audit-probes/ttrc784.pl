my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } print join(",", map { $_ // "u" } $&, c()), "\n";
