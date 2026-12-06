my %x = (k => 1); sub c { delete $x{k}; "c" } for my $e (exists $x{k}) { c(); print $e // "u", "\n" }
