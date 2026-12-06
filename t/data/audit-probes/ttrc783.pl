my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } print join(",", map { c(); $_ // "u" } $&), "\n";
