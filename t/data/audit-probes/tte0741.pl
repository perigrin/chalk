"a" =~ /(a)/; sub c { "b" =~ /(b)/; "c" } my @l = reverse($1, c()); print join(",", map { $_ // "u" } @l), "\n";
