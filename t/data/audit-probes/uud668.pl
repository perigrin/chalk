$, = ""; sub f { join ",", map { $_ // "u" } @_ } print f($0 ne "", $0 = "z"), "\n";
