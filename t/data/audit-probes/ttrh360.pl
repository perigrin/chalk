my $x = -9223372036854775808; sub f { join ",", map { $_ // "u" } @_ } print f(++$x, ++$x), "\n";
