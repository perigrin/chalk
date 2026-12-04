my $x = 1; my $r = \$x; my $rr = \$r; sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g($$$rr), "\n";
