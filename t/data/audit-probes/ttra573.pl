my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } my @t = (@{$o->{l}}, c()) x 2; print "@t\n";
