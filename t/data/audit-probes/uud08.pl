my @a = (1,2,3); my $r = \$a[0]; sub f { join ",", map { $_ // "u" } @_ } print f(shift(@a), $$r = 9), "\n";
