"a" =~ /(a)/; sub g { "b" =~ /(b)/; join ",", map { $_ // "u" } @_ } print g($1), "\n";
