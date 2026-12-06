my $x = 1; for my $e ($x) { sub { $x = 9 }->(); print $e // "u", "\n" }
