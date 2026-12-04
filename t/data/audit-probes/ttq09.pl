my $u; sub f { join ",", map { $_ // "u" } @_ } print f($u++, $u++, $u), "\n";
