my $x = 1; my %r = (k => \$x); sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(${$r{k}}, c()), "\n";
