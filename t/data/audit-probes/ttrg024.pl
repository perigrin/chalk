my $f = sub { 1 }; my @l = ($f, $f); print $l[0] == $l[1] ? "same" : "diff", "\n";
