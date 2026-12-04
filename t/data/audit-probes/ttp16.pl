our $x = 1; sub g { $_[0] } sub f { join ",", map { $_ // "u" } @_ } print f(g($x), $x = 9), f(local $x = 3, g($x)), "$x\n";
