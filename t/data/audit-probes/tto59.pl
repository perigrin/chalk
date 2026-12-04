sub f1 { 1 } sub f2 { 1 } print main->can("f1") == main->can("f2") ? "same" : "diff", UNIVERSAL::can("main", "f1") == \&f1 ? "same" : "diff", "\n";
