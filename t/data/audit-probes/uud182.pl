my @a = (1,2,3); sub f { join ",", map { $_ // "u" } @_ } print f(map({ $_ + 0 } @a), $a[1] = 9), "\n";
