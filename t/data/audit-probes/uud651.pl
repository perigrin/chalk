"ab" =~ /(a)/; sub c { "ab" =~ /(ab)/; "c" } my @l = ($+[0], c()); print join(",", map { $_ // "u" } @l), "\n";
