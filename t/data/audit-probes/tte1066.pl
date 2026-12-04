my $x = 1; sub c { do { $_ = 9 for $x; 0 }; "c" } my @o; for my $e ($x, c()) { push @o, $e // "u" } print "@o\n";
