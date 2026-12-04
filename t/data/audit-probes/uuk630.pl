my $x = 1; my @o; for my $e ((sub { $_[0] })->($x)) { $x = 9; push @o, $e // "u" } print "@o\n";
