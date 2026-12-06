my $r = [1, 2]; sub c { push @$r, 9; "c" } sub f { join ",", @_ } print &f(@$r, c()), "\n";
