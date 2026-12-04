my $x = {a => 1}; my @o; for my $e (keys %$x) { $x->{b} = 9; push @o, $e // "u" } print "@o\n";
