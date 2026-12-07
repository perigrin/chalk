my @r = ({ n => 'b', a => 2 }, { n => 'a', a => 2 }, { n => 'c', a => 1 }); print join(",", map { $_->{n} } sort { $a->{a} <=> $b->{a} or $a->{n} cmp $b->{n} } @r), "\n";
