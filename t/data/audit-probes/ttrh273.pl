my $x = "3 "; sub f { join ",", map { $_ // "u" } @_ } print f($x--, $x--), "\n";
