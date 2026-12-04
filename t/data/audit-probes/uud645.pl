"a" =~ /(?<n>a)/; sub c { "b" =~ /(?<n>b)/; "c" } my @l = ($+{n}, c()); print join(",", map { $_ // "u" } @l), "\n";
