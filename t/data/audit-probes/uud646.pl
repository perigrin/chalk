"a" =~ /(?<n>a)/; sub c { "b" =~ /(?<n>b)/; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($+{n}, c()), "\n";
