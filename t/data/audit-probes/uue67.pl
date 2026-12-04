my @a = (1..3); $_ *= 2 for @a; my @b = map { $_ + 1 } @a; s/^/x/ for @b; my @c = map { s/x//r } @b; print "@a|@b|@c\n";
