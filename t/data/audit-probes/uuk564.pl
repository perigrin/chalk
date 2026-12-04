my $x = {a => 1}; my @o; for my $e (exists $x->{b}) { $x->{b} = 9; push @o, $e // "u" } print "@o\n";
