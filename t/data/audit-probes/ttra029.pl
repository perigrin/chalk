my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub f { join ",", @_ } my @w = (@$r, c()); print f(@w), "\n";
