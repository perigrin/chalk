my %h = (a => 1); sub c { $h{a} = 9; "c" } sub f { join ",", @_ } print &f(values %h, c()), "\n";
