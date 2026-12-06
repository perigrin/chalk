my $x = "ab"; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $x =~ s/a/z/ } print g($x), "\n";
