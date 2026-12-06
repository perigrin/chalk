my $x = "a"; sub c { $x = "z"; "c" } for my $e ($x =~ /(a)/) { c(); print $e // "u", "\n" }
