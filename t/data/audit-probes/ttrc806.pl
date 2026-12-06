my $x = sub { 1 }; sub c { $x = sub { 9 }; "c" } for my $e ($x->()) { c(); print $e // "u", "\n" }
