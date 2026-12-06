package P; sub l { (3, 1, 2) } package main; my @s = sort { $a <=> $b } P->l; print "@s\n";
