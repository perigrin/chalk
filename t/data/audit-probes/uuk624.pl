my $x = 1; my @o; for my $e ((sub { $x })->()) { $x = 9; push @o, $e // "u" } print "@o\n";
