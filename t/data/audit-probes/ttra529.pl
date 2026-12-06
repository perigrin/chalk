my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub f { my @c = @_; join ",", @c } print f(@$r, c()), "\n";
