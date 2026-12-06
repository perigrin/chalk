my %h = (a => 1); sub c { $h{a} = 9; "c" } sub f { join ",", @_ } sub t { @_ = (values %h, c()); &f } print t(), "\n";
