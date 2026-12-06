my %h = (a => 1); sub c { $h{a} = 9; "c" } sub f { my @c = @_; join ",", @c } print f(values %h, c()), "\n";
