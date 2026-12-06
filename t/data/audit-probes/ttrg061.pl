my @a = (1); sub ra { \$_[0] } print ra($a[0]) == \$a[0] ? "same" : "diff", "\n";
