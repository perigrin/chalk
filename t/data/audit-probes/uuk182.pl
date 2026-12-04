my @x = (1); my $r = \@x; sub c { $r->[0] = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(@x, c()), "\n";
