sub f1 { 1 } sub f2 { 1 } print main->can("f1") == main->can("f2") ? "same" : "diff", "\n";
