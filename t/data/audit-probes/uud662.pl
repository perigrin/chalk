$! = 1; sub f { join ",", map { $_ // "u" } @_ } print f($!+0, $! = 2), "\n";
