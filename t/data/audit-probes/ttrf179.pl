my $x = "ab"; for my $e ($x) { substr($x, 0, 1) = "z"; print $e // "u", "\n" }
