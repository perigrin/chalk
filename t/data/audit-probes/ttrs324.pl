my @s; push @s, sub { 1 } for 1 .. 2; print $s[0] == $s[1] ? "same" : "diff", "\n";
