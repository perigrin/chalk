my @x = (1, 2); sub c { $x[1] = 9; "c" } package P { sub m { shift; return (grep { 1 } @x, main::c()) } } print join(",", P->m), "\n";
