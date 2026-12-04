my $x = "ab"; sub f { join ",", map { $_ // "u" } @_ } print f(chop($x), $x = 9), "\n";
