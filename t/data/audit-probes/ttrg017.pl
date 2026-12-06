my @s = map { sub { 1 } } 1 .. 2; print $s[0] == $s[1] ? "same" : "diff", "\n";
