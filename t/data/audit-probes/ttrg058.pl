my @a = (1); my ($r) = \(@a); print $r == \$a[0] ? "same" : "diff", "\n";
