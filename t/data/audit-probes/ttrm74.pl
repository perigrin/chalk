my $t = {l => [3, 1, 2]}; my @s = sort { $a <=> $b } @{$t->{l}}; @{$t->{l}} = sort { $b <=> $a } @{$t->{l}}; print "@s|@{$t->{l}}\n";
