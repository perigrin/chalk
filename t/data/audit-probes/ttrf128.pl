my $x = "ab"; sub g { $x =~ tr/a/z/; join ",", map { $_ // "u" } @_ } print g($x), "\n";
