my %h = (a => 1); sub c { $h{a} = 9; "c" } sub f { join ",", @_ } my @w = (values %h, c()); print f(@w), "\n";
