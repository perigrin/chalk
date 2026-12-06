my $x = "1e2"; sub f { join ",", map { $_ // "u" } @_ } print f($x--, $x--), "\n";
