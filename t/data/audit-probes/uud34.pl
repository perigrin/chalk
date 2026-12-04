my %h = (a=>1); sub c { $h{a} = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(values(%h), c()), "\n";
