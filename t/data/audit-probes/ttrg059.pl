my @a = (1); my @r = map { \$_ } @a; print $r[0] == \$a[0] ? "same" : "diff", "\n";
