my @r = map { $_->[1] } sort { $a->[0] <=> $b->[0] } map { [length($_), $_] } qw(ccc a bb); print "@r\n";
