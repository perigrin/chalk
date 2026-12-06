sub f { defined $_[1] ? "d" : "u" } print f(1), f(1, undef), f(1, 0), scalar(@{[f()]}), "\n";
