my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } eval { die @{$o->{l}}, c(), "\n" }; print $@;
