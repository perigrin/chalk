my @a = (1,2,3); my $r = \$a[0]; sub g { $$r = 9; join ",", map { $_ // "u" } @_ } print g(shift(@a)), "\n";
