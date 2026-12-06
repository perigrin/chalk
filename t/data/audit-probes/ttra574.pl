my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } my $t = {k => [@{$o->{l}}, c()]}; print "@{$t->{k}}\n";
