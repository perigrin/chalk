my @a = (1); my $r; for (@a) { $r = \$_ } print $r == \$a[0] ? "same" : "diff", "\n";
