my $x = "a"; sub c { $x = 9; "c" } for my $e ((my $cp = $x)) { c(); print $e // "u", "\n" }
