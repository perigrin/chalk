my @a = (1,2,3); my $r = \$a[1]; sub f { join ",", map { $_ // "u" } @_ } print f(splice(@a, 1, 1), $$r = 9), "\n";
