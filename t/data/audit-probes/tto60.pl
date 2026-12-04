package P; sub m { 1 } package Q; our @ISA = "P"; package main; print Q->can("m") == P->can("m") ? "same" : "diff", Q->can("m") == \&P::m ? "same" : "diff", "\n";
