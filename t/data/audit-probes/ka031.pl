our %SO = (); our %T; $T{a} = 1; $SO{$_}++ for qw(x y x); print scalar(keys %SO), $SO{x}, exists $T{a} ? "e" : "n", "\n";
