my $x = "a"; sub c { $x = 9; "c" } for my $e ($x =~ s/z/b/r =~ s/y/c/r) { c(); print $e // "u", "\n" }
