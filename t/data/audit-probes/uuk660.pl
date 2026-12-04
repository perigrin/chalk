my $x = 1; sub lx :lvalue { $x } my @o; for my $e (lx()) { $x = 9; push @o, $e // "u" } print "@o\n";
