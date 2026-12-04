my $x = {a=>1};  sub c { $x->{a} = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(values(%$x), c()), "\n";
