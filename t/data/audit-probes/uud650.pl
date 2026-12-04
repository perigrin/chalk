"ab" =~ /(a)/; sub f { join ",", map { $_ // "u" } @_ } print f($+[0], "ab" =~ /(ab)/), "\n";
