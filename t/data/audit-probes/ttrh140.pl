my $x = "9z"; sub f { join ",", map { $_ // "u" } @_ } print f(++$x, ++$x), "\n";
