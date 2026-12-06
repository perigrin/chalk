my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } for my $e ($&) { c(); print $e // "u", "\n" }
