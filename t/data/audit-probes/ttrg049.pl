package P; sub AUTOLOAD { 1 } package main; print P->can("zz") ? "t" : "f", "\n";
