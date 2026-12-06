my $x = {}; sub f { join ",", map { $_ // "u" } @_ } print f(++$x->{k}, ++$x->{k}), "\n";
