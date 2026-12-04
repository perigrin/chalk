my @a = (1.5..4.5); my @b = ("x".."ab"); my ($lo, $hi) = (2, 4); my @c = ($lo..$hi); my @d = ($lo..$hi)[1]; my @e = map { $_ * $_ } $lo..$hi; print "@a|", scalar(@b), "|@c|@d|@e\n";
