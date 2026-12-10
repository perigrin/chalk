my @a = qw(x y z); my @o; while (my ($i, $v) = each @a) { push @o, "$i$v" } print "@o\n";
