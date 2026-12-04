my @lines = ("b 2", "a 1", "c 3"); my @sorted = map { $_->[1] } sort { $a->[0] <=> $b->[0] } map { [(split)[1], $_] } @lines; print join("|", @sorted), "\n";
