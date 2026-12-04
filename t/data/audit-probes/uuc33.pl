use builtin qw(indexed); no warnings; my @a = qw(a b c); for my ($i, $v) (indexed @a) { print "$i$v;" } print "\n";
