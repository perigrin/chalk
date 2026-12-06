my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } sub r { return ($&, c()) } print join(",", map { $_ // "u" } r()), "\n";
