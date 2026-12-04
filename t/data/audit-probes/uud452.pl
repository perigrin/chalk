my $x = "a\n"; sub f { join ",", map { $_ // "u" } @_ } print f(chomp($x), $x = 9), "\n";
