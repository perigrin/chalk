my $x = "a"; my $w = 0; sub g { $w = 9; join ",", map { $_ // "u" } @_ } print g(($x =~ s/a/b/r)), "\n";
