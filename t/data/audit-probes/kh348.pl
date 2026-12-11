sub f { 1 } { no warnings 'redefine'; *f = sub { 3 }; } print f(), "\n";
