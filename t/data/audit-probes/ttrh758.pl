my @x; sub f { join ",", map { $_ // "u" } @_ } print f(++$x[0][0], ++$x[0][0]), "\n";
