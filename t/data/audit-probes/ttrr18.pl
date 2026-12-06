my @rows = ([1]); for my $r (1 .. 5) { my @p = @{$rows[-1]}; push @rows, [1, (map { $p[$_] + $p[$_ + 1] } 0 .. $#p - 1), 1] } print join(" | ", map { "@$_" } @rows), "\n";
