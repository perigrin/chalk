sub f { 1 } sub g { 2 } { no warnings 'redefine'; local *f = \&g; print f() } print f(), "\n";
