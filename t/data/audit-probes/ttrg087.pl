my @a = ([2], [1]); my @b = sort { $a->[0] <=> $b->[0] } @a; print $a[0] == $b[1] ? "same" : "diff", "\n";
