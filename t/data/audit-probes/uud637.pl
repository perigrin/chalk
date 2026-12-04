"a" =~ /(a)/; my @l = ($&, "b" =~ /(b)/); print join(",", map { $_ // "u" } @l), "\n";
