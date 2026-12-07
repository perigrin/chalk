my @r = map { +{ n => $_ } } qw(x y); print scalar(@r), $r[1]{n}, ref $r[0], "\n";
