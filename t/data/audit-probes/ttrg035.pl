sub f1 { 1 } print "" . \&f1 eq "" . \&f1 ? "same" : "diff", "\n";
