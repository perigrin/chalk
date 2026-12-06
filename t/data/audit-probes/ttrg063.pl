my $x = 1; sub ra { my $v = shift; \$v } print ra($x) == \$x ? "same" : "diff", "\n";
