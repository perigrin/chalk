our $x = 1; sub c { $x = 9; "c" } my @o; for my $e ($main::x, c()) { push @o, $e // "u" } print "@o\n";
