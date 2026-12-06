my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } my @t = (@{$o->{l}}, map { c() } 1); print "@t\n";
