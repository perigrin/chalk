my @x = (2, 1); my @o; for my $e ($x[1]) { @x = sort @x; push @o, $e // "u" } print "@o\n";
