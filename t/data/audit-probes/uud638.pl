"a" =~ /(a)/; sub f { join ",", map { $_ // "u" } @_ } print f($&, "b" =~ /(b)/), "\n";
