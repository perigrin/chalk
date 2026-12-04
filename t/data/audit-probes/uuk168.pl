my @x = (1); my $r = \@x; my @o; for my $e ($r->[0]) { $x[0] = 9; push @o, $e // "u" } print "@o\n";
