my @r = map { $_->[0] } sort { $a->[1] <=> $b->[1] or $a->[0] cmp $b->[0] } map { [$_, tr/a//] } qw(banana apple cat aa); print "@r\n";
