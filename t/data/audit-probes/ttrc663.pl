my $x = "a"; sub c { undef $x; "c" } for my $e (defined($x)) { c(); print $e // "u", "\n" }
