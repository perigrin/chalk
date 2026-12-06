my $x = "a"; my $rx = \$x; sub c { $x = 9; "c" } for my $e ($$rx =~ s/z/b/r) { c(); print $e // "u", "\n" }
