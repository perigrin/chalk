sub f1 { 1 } print \&f1 == \&main::f1 ? "same" : "diff", "\n";
