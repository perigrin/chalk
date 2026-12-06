sub f { 1 } *g = \&f; print g(), defined &g ? "d" : "u", "\n";
