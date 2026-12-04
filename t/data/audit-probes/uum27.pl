my @a = (3, 1, 2); sub f { @_ = sort { $a <=> $b } @_; "@_" } print f(@a), "|@a\n";
