my %h = (a => 1); sub c { $h{a} = 9; "c" } sub f { join ",", @_ } sub t { @_ = (values %h, c()); goto &f } print t(), "\n";
