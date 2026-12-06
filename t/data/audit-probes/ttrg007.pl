sub f1 { 1 } print \&f1 == UNIVERSAL::can("main", "f1") ? "same" : "diff", "\n";
