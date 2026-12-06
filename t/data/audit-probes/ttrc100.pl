our $x = "a"; sub c { $x = 9; "c" } for my $e ($x =~ s/z/b/r) { c(); print $e // "u", "\n" }
