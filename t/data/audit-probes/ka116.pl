my @w = qw(foo bar); my @u = map { s/o/0/gr } @w; print "@w @u\n";
