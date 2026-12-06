my $x = "ab"; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $x =~ tr/a/z/ } print g($x), "\n";
