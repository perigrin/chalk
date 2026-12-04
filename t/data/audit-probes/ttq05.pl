our $x = 1; sub f { join ",", map { $_ // "u" } @_ } { local $x; print f($x++), "$x\n"; }
