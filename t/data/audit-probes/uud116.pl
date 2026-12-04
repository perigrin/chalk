my @a = (1,2,3); sub f { join ",", map { $_ // "u" } @_ } print f($a[-1], push @a, 9), "\n";
