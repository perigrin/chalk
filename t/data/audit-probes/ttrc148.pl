my $x = "a"; sub c { $x = 9; "c" } for my $e ($x =~ tr/z/b/r) { c(); print $e // "u", "\n" }
