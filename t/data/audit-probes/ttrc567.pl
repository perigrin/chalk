my $x = 1; sub c { $x = 9; "c" } for my $e ($x++) { c(); print $e // "u", "\n" }
