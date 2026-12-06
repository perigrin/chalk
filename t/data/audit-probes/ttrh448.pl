my $x = "zZ9"; sub f { join ",", map { $_ // "u" } @_ } print f(++$x, ++$x), "\n";
