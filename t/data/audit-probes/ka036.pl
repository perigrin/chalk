our $D = 1; sub show { $D } sub with { local $D = 2; show() } print show(), with(), show(), "\n";
