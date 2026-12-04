my $x = [1]; sub c { push @$x, 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(scalar(@$x), c()), "\n";
