my $x = 0; sub c { $x ||= 5; "c" } my @o; for my $e ($x, c()) { push @o, $e // "u" } print "@o\n";
