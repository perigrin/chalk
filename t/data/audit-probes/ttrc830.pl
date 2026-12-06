my $x = "a"; my $w = \$x; sub c { $w = \"n"; "c" } for my $e ($$w) { c(); print $e // "u", "\n" }
