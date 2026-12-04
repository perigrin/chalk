"a" =~ /(?<n>a)/; sub f { join ",", map { $_ // "u" } @_ } print f($+{n}, "b" =~ /(?<n>b)/), "\n";
