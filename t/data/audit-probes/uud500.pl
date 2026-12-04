my $x = [1];  sub f { join ",", map { $_ // "u" } @_ } print f(@{$x}[0], $x->[0] = 9), "\n";
