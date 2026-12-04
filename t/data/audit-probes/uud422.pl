my $x = "a"; sub f { join ",", map { $_ // "u" } @_ } print f(($x =~ tr/a/b/r), $x = 9), "\n";
