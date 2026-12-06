my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub f { join ",", @_ } my @w = (@$r, c()); print f(@w), "\n";
