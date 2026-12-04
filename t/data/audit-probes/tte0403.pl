my $r = [1, 2]; sub c { $r->[1] = 9; "c" } my @o; for my $e (@$r, c()) { push @o, $e // "u" } print "@o\n";
