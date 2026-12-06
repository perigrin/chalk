my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } sub f { join ",", @_ } print &f(@{$o->{l}}, c()), "\n";
