"a" =~ /(a)/; sub c { "b" =~ /(b)/; "c" } print join(",", map { $_ // "u" } ($1, c())[0, 1]), "\n";
