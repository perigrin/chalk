my @a = (1, 2, 3); $_ *= 2 for @a; my @b = map { $_ + 1 } @a; s/^/x/ for @b; my @c = grep { $_ > 2 } @a; print "@a|@b|@c\n";
