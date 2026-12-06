my $x = {}; sub f { join ",", map { $_ // "u" } @_ } print f($x->{a}{b}++, $x->{a}{b}++), "\n";
