my @x; sub f { join ",", map { $_ // "u" } @_ } print f($x[2]--, $x[2]--), "\n";
