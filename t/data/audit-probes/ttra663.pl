my @x = (1, 2); sub c { $x[1] = 9; "c" } package P { sub m { shift; return (reverse @x, main::c()) } } print join(",", P->m), "\n";
