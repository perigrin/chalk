my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub f { join ",", @_ } print &f(@$r, c()), "\n";
