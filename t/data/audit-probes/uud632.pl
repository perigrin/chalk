"a" =~ /(a)/; sub f { join ",", map { $_ // "u" } @_ } print f($1, "b" =~ /(b)/), "\n";
