my @x = (2, 1); sub c { $x[1] = 9; "c" } package P { sub m { shift; return (sort { $a <=> $b } @x, main::c()) } } print join(",", P->m), "\n";
