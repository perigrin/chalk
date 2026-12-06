my $x = 1; sub c { $x = 9; "c" } sub f { join ",", @_ } my @w = ($x, c()); print f(@w), "\n";
