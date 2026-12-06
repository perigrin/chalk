my @a = reverse sort { length($a) <=> length($b) } qw(bb a ccc dd e); print "@a\n";
