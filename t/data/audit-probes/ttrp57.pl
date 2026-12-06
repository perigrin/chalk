sub f { "f" } BEGIN { *g = \&f } print g(), "\n";
