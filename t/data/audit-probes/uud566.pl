our $x = 1; sub f { join ",", map { $_ // "u" } @_ } print f($main::x, $x = 9), "\n";
