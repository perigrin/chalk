my $x = 1; sub st { $x = 9 } for my $e ($x) { st(); print $e // "u", "\n" }
