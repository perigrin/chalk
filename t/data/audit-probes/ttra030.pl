my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub f { my @c = @_; join ",", @c } print f(@$r, c()), "\n";
