my $x = "ab"; sub g { $x =~ s/a/z/; join ",", map { $_ // "u" } @_ } print g($x), "\n";
