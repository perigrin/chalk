my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } my @t = (@{$o->{l}}, c())[-1, 0]; print "@t\n";
