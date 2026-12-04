my @x = (1, 2); my @o; for my $e ($x[$#x]) { push @x, 9; push @o, $e // "u" } print "@o\n";
