my $x = "a"; my $cp; sub c { $cp = 9; "c" } for my $e (($cp = $x)) { c(); print $e // "u", "\n" }
