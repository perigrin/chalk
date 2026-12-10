my @a = (1 .. 6); my @o; while (my @c = splice(@a, 0, 2)) { push @o, join '+', @c } print "@o\n";
