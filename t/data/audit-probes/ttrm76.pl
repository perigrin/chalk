my @a = (2, 1); my @b = sort { $a <=> $b } @a; my @c = sort { $b <=> $a } @b; print "@b @c ", "@a", "\n";
