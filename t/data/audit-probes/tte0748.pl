"a" =~ /(a)/; sub c { "b" =~ /(b)/; "c" } my @l = grep { defined } $1, c(); print join(",", map { $_ // "u" } @l), "\n";
