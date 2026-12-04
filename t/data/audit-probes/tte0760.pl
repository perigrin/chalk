local $_ = 1; sub c { $_ = 9; "c" } my @o; for my $e ($_, c()) { push @o, $e // "u" } print "@o\n";
