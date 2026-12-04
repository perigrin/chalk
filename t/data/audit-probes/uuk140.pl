my $x = 1; my $o = {k => \$x}; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(${$o->{k}}, c()), "\n";
