my $x = "ab"; sub g { $x = "zzz"; join ",", map { $_ // "u" } @_ } print g(length($x)), "\n";
