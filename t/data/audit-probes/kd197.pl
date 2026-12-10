my @w = ([1, 2], [3]); my @t = splice @w, 0, 1; push @{ $t[0] }, 9; print "@{$t[0]}|", scalar(@w), "\n";
