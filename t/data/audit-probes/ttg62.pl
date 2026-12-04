my @a = (1) x 5; my @b = (1, 2) x 2; my $s = "-" x 10; my @c = ("a") x 0; my @d = (0) x 3; print "@a|@b|$s|", scalar(@c), "|@d\n";
