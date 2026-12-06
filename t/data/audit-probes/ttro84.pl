package B1; sub hi { "B1" } package B2; sub hi { "B2" } package K; our @ISA = ("B1"); package main; print K->hi; @K::ISA = ("B2"); print K->hi, "\n";
