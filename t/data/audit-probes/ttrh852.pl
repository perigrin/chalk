my %x = (k => 1); local $x{k}; sub f { join ",", map { $_ // "u" } @_ } print f(++$x{k}, ++$x{k}), "\n";
