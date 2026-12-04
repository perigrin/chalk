"a" =~ /(a)/; sub g { "b" =~ /(b)/; join ",", map { $_ // "u" } @_ } print g($&), "\n";
