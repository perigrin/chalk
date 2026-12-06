my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } sub f { my @c = @_; join ",", @c } print f(@{$o->{l}}, c()), "\n";
