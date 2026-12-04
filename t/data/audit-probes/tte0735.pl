"a" =~ /(a)/; my @o; push @o, $1, ("b" =~ /(b)/); print join(",", map { $_ // "u" } @o), "\n";
