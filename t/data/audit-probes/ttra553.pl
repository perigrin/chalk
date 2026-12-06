my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } sub r { (@{$o->{l}}, c()) } my $n = () = r(); my @l = r(); print "$n @l\n";
