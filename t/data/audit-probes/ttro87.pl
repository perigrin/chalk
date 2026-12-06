package K; sub m { "K::m(@_)" } package main; print K->m(1), " ", K::m(1), " ", K->can("m")->("x", 2), "\n";
