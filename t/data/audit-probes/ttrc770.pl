my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } for my $e ($1) { c(); print $e // "u", "\n" }
