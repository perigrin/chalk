my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } package P { sub m { shift; return (map { @$_ } @x, main::c()) } } print join(",", P->m), "\n";
