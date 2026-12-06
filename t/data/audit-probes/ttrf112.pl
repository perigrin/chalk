my $x = "a\n"; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { chomp $x } print g($x), "\n";
