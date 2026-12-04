my $x = {a => 1}; sub c { $x->{b} = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(exists $x->{b}, c()), "\n";
