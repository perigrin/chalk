my $x = []; sub f { join ",", map { $_ // "u" } @_ } print f($x->[1]++, $x->[1]++), "\n";
