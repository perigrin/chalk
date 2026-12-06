my %h = (a => 1); sub c { $h{a} = 9; "c" } package P { sub m { shift; return (values %h, main::c()) } } print join(",", P->m), "\n";
