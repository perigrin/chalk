my @a = (1,2,3); my $r = \$a[2]; sub c { $$r = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(pop(@a), c()), "\n";
