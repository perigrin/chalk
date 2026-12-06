my $x = 1; for my $e ($x) { eval { $x = 9; die "d\n" }; print $e // "u", "\n" }
