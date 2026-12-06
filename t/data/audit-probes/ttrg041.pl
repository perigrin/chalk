sub f1 { 1 } print main->can("nope") ? "t" : "f", defined(main->can("nope")) ? "d" : "u", "\n";
