my $r = [1, 2]; sub c { $r->[0] = 9; "c" } my @o; for my $e ($r->[0], c()) { push @o, $e // "u" } print "@o\n";
