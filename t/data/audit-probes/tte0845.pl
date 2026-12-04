my $x = 1; my $cf = sub { $x }; sub c { $x = 9; "c" } my @o; for my $e ($cf->(), c()) { push @o, $e // "u" } print "@o\n";
