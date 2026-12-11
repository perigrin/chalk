my @a = (1, 2); my @o = map { undef $_; 1 } @a; print scalar(grep { defined } @a), "\n";
