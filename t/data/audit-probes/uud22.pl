my @a = (1,2,3); my $r = \$a[1]; sub c { $$r = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(splice(@a, 1, 1), c()), "\n";
