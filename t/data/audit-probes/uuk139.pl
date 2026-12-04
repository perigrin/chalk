my $x = 1; my $o = {k => \$x}; sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(${$o->{k}}), "\n";
