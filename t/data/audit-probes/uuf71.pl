my @a = ((1, 2) x 2, 3); my @b = ("-") x @a; my @c = (0) x 0; my ($p, $q) = (7) x 2; my %h; @h{qw(a b)} = (1) x 2; print "@a|@b|", scalar(@c), "|$p$q|$h{a}$h{b}\n";
