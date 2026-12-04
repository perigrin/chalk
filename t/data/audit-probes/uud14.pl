my @a = (1,2,3); my $r = \$a[2]; sub f { join ",", map { $_ // "u" } @_ } print f(pop(@a), $$r = 9), "\n";
