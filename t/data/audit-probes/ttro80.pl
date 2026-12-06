package G; sub DESTROY { } sub AUTOLOAD { "a" } sub real { "r" } package main; print G->real, G->fake, G::fake2(), "\n";
