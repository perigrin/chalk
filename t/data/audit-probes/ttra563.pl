my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } package P { sub m { shift; return (@{$o->{l}}, main::c()) } } print join(",", P->m), "\n";
