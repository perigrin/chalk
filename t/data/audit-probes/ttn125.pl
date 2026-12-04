package P; sub new { bless {}, shift } sub m { __PACKAGE__ . ":" . ref($_[0]) } package Q; our @ISA = "P"; package main; print P->new->m, Q->new->m, "\n";
