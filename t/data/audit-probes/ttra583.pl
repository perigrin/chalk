my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } my @t = map { $_ } (@{$o->{l}}, c()); print "@t\n";
