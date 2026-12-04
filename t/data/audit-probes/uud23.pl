my @a = (1,2,3); my $r = \$a[1]; sub g { $$r = 9; join ",", map { $_ // "u" } @_ } print g(splice(@a, 1, 1)), "\n";
