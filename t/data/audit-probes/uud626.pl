$_ = 1; sub f { join ",", map { $_ // "u" } @_ } print f($_, $_ = 9), "\n";
