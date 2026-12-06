my $r = [1, 2]; sub c { push @$r, 9; "c" } sub f { my @c = @_; join ",", @c } print f(@$r, c()), "\n";
