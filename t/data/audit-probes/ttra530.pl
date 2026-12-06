my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub f { join ",", @_ } print &f(@$r, c()), "\n";
