my @x = (1, 2); sub c { $x[1] = 9; "c" } package P { sub m { shift; return (@x[0, 1], main::c()) } } print join(",", P->m), "\n";
