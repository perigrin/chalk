my @r = sort { $a->{n} <=> $b->{n} or $b->{v} <=> $a->{v} } ({n => 1, v => 1}, {n => 0, v => 2}, {n => 1, v => 3}); print join(",", map { $_->{v} } @r), "\n";
