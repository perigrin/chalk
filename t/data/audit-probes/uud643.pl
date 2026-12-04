"a" =~ /(?<n>a)/; my @l = ($+{n}, "b" =~ /(?<n>b)/); print join(",", map { $_ // "u" } @l), "\n";
