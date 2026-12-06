package B1; sub hi { "B1" } package K; our @ISA = ("B1"); package main; print K->hi; @K::ISA = (); print eval { K->hi } // "gone", "\n";
