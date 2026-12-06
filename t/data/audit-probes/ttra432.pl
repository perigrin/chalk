my $x = 1; sub c { $x = 9; "c" } sub f { join ",", @_ } sub t { @_ = ($x, c()); &f } print t(), "\n";
