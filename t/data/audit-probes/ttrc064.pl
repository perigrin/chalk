my $x = "a"; sub c { $x = 9; "c" } for my $e (lc($x) =~ s/z/b/r) { c(); print $e // "u", "\n" }
