my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub f { join ",", @_ } sub t { @_ = (@$r, c()); goto &f } print t(), "\n";
