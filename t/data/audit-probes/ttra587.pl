my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } my $s = join("", @{$o->{l}}, c()) . "!"; print "$s\n";
