my $x = "a"; sub f { join ",", map { $_ // "u" } @_ } print f(($x =~ s/a/b/r), $x = 9), "\n";
