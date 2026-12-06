sub by_len { length($a) <=> length($b) || $a cmp $b } my @a = sort by_len qw(bb a ccc aa c); print "@a\n";
