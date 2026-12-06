my @s = map { my $v = $_; sub { $v } } 1 .. 2; print $s[0] == $s[1] ? "same" : "diff", "\n";
