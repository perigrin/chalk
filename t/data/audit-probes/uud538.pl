my $x = {a=>[1]};  sub c { $x->{a}[0] = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($x->{a}[0], c()), "\n";
