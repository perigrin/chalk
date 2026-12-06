my $r = [1, 2]; sub c { $r->[1] = 9; "c" } package P { sub m { shift; return (@$r, main::c()) } } print join(",", P->m), "\n";
