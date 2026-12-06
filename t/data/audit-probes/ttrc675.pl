my $x = "a"; sub c { $x = "zzz"; "c" } for my $e (length($x)) { c(); print $e // "u", "\n" }
