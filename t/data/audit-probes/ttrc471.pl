my %x = (k => 1); sub c { %x = (j => 2); "c" } for my $e (keys %x) { c(); print $e // "u", "\n" }
