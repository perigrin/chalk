my $x = 1; my %r = (k => \$x); sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(${$r{k}}), "\n";
