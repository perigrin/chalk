"a" =~ /(a)/; sub c { "b" =~ /(b)/; "c" } my @l = map { $$_ } \($1, c()); print join(",", map { $_ // "u" } @l), "\n";
