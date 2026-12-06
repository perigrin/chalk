my $r = [1, 2]; sub c { $_++ for @$r; "c" } package P { sub m { shift; return (@$r, main::c()) } } print join(",", P->m), "\n";
