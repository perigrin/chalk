my $r = [1, 2]; sub c { push @$r, 9; "c" } package P { sub m { shift; return (@$r, main::c()) } } print join(",", P->m), "\n";
