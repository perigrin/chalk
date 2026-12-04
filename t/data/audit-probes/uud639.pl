"a" =~ /(a)/; sub c { "b" =~ /(b)/; "c" } my @l = ($&, c()); print join(",", map { $_ // "u" } @l), "\n";
