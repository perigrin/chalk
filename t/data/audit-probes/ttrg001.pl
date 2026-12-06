sub f1 { 1 } print main->can("f1") == \&f1 ? "same" : "diff", "\n";
