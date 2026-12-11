sub f { 1 } sub g { 2 } for my $i (1, 2) { no warnings 'redefine'; local *f = $i == 1 ? \&g : \&f; print f() } print f(), "\n";
