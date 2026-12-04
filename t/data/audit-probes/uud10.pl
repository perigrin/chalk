my @a = (1,2,3); my $r = \$a[0]; sub c { $$r = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(shift(@a), c()), "\n";
