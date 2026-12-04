"a" =~ /(?<n>a)/; sub g { "b" =~ /(?<n>b)/; join ",", map { $_ // "u" } @_ } print g($+{n}), "\n";
