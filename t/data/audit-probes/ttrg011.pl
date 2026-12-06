sub f1 { 1 } *f2 = \&f1; print \&f1 == \&f2 ? "same" : "diff", "\n";
