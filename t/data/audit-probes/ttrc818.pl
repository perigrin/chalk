my $x = "a"; my @w = (\$x); sub c { $x = 9; "c" } for my $e (${$w[0]}) { c(); print $e // "u", "\n" }
