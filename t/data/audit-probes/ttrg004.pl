sub f1 { 1 } print \&f1 == *f1{CODE} ? "same" : "diff", "\n";
