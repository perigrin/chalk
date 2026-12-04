"a" =~ /(a)/; sub c { "b" =~ /(b)/; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($&, c()), "\n";
