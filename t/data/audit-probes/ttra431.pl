my $x = 1; sub c { $x = 9; "c" } sub f { join ",", @_ } sub t { @_ = ($x, c()); goto &f } print t(), "\n";
