my $r = [1, 2]; sub c { push @$r, 9; "c" } sub f { join ",", @_ } my @w = (@$r, c()); print f(@w), "\n";
