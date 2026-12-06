my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } my $f = sub { (@{$o->{l}}, c()) }; print join(",", $f->()), "\n";
