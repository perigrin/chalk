my @x = (1, 2); my @o; for my $e ($x[1]) { @x = reverse @x; push @o, $e // "u" } print "@o\n";
