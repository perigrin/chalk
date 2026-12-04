"ab" =~ /(a)/; sub g { "ab" =~ /(ab)/; join ",", map { $_ // "u" } @_ } print g($+[0]), "\n";
