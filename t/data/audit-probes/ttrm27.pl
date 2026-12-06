my @r = sort { $a->{n} cmp $b->{n} } ({n => "b", v => 1}, {n => "a", v => 2}); print join(",", map { $_->{v} } @r), "\n";
