"ab" =~ /(a)/; sub c { "ab" =~ /(ab)/; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($+[0], c()), "\n";
