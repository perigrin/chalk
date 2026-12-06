my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub f { join ",", @_ } sub t { @_ = (@$r, c()); goto &f } print t(), "\n";
