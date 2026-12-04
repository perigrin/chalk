my @a = (1..3); my @b = map { $_++ } @a; print "@a|@b\n"; my @c = grep { $_-- } @a; print "@a|@c\n";
