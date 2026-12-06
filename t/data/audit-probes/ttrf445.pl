our $x = 1; for my $e ($x) { local $x = 9; print $e // "u", "\n" }
