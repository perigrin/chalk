my %x = (k => "a"); sub f { join ",", map { $_ // "u" } @_ } print f(++$x{k}, ++$x{k}), "\n";
