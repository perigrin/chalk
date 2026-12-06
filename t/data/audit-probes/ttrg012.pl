sub f1 { 1 } *f2 = \&f1; print main->can("f2") == \&f1 ? "same" : "diff", "\n";
