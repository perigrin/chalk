my $x = "a"; sub lv :lvalue { $x } sub c { $x = 9; "c" } for my $e (lv()) { c(); print $e // "u", "\n" }
