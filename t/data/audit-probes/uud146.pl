my @a = (1,2,3); sub f { join ",", map { $_ // "u" } @_ } print f((1, @a)[2], $a[1] = 9), "\n";
