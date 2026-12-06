use feature 'current_sub'; sub f1 { __SUB__ == \&f1 ? "same" : "diff" } print f1(), "\n";
