"a" =~ /(a)/; my @l = ($1, "b" =~ /(b)/); print join(",", map { $_ // "u" } @l), "\n";
