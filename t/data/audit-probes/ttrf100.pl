my $x = "a\n"; sub g { chomp $x; join ",", map { $_ // "u" } @_ } print g($x), "\n";
