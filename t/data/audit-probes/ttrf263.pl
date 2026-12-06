my $x = "ab"; for my $e ($x) { pos($x) = 1; print $e // "u", "\n" }
