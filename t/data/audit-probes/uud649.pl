"ab" =~ /(a)/; my @l = ($+[0], "ab" =~ /(ab)/); print join(",", map { $_ // "u" } @l), "\n";
