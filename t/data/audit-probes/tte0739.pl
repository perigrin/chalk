"a" =~ /(a)/; sub c { "b" =~ /(b)/; "c" } sub r { return ($1, c()) } print join(",", map { $_ // "u" } r()), "\n";
