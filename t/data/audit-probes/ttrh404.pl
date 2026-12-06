my $x = "ab-c"; sub f { join ",", map { $_ // "u" } @_ } print f(++$x, ++$x), "\n";
