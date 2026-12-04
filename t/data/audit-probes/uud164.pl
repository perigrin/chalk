my @a = (1,2,3); sub f { join ",", map { $_ // "u" } @_ } print f(sort({ $b <=> $a } @a), $a[1] = 9), "\n";
