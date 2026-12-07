my @w = sort { lc($a) cmp lc($b) } qw(b A c); print "@w ", ("a" lt "b") ? 1 : 0, ("10" == 10.0) ? 1 : 0, "abc" x 0, "|\n";
