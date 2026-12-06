my $x = "zz"; sub f { join ",", map { $_ // "u" } @_ } print f($x++, $x++), "\n";
