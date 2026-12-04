package P; sub m { 1 } package Q; our @ISA = "P"; sub m { 2 } package main; print Q->can("m") == P->can("m") ? "same" : "diff", Q->can("m") == \&Q::m ? "same" : "diff", "\n";
