my $x = 1; sub ra { \$_[0] } print ra($x) == \$x ? "same" : "diff", "\n";
