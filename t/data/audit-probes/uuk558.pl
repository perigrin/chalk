my $x = {a => 1}; my @o; for my $e (scalar(keys %$x)) { $x->{b} = 9; push @o, $e // "u" } print "@o\n";
