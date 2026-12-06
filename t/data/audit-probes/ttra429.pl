my $x = 1; sub c { $x = 9; "c" } sub f { my @c = @_; join ",", @c } print f($x, c()), "\n";
