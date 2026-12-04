my $x = "ab"; sub g { $x = "zz"; join ",", map { $_ // "u" } @_ } print g(($x =~ /(a)/)[0]), "\n";
