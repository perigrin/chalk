my @c = (a => 1, b => 2); my @o; while (my ($k, $v) = splice @c, 0, 2) { push @o, "$k=$v" } print "@o|", scalar(@c), "\n";
