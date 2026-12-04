my $x = "a"; sub g { my $q = 1; join ",", map { $_ // "u" } @_ } print g(($x =~ s/a/b/r)), "\n";
