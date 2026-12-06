my $x = 1; sub c { $x = 9; "c" } package P { sub m { shift; return ($x, main::c()) } } print join(",", P->m), "\n";
