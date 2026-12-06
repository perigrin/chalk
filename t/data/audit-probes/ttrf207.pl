my $x = 1; for my $e ($x) { $x ||= 9; $x &&= 8; print $e // "u", "\n" }
