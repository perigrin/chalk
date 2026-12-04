my @x = (1, 2); sub c { push(@x, 9); "c" } my @o; for my $e ($#x, c()) { push @o, $e // "u" } print "@o\n";
