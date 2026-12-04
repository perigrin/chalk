our $x = 1; sub f { join ",", map { $_ // "u" } @_ } print f($x, $x = 9), f($x, $x++), f($x, ++$x), "$x\n";
