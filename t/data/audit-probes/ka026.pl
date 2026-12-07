sub tbl { return ({ a => 'r', o => ['**'] }, { a => 'l', o => ['*', '/'] }) } my @t = tbl(); print scalar(@t), " ", $t[1]{o}[1], " ", join(",", map { $_->{a} } @t), "\n";
