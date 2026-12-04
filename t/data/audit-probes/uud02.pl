my @a = (1,2,3); sub f { join ",", map { $_ // "u" } @_ } print f(shift(@a), $a[0] = 9), "\n";
