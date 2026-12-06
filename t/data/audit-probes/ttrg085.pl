my @a = ([1], [2]); my @b = @a; print $a[0] == $b[0] ? "same" : "diff", \@a == \@b ? "same" : "diff", "\n";
