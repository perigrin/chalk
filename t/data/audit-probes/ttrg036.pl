sub f1 { 1 } print \&f1 eq main->can("f1") ? "same" : "diff", "\n";
