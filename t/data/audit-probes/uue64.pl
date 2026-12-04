my @a = map { $_ * 2 } grep { $_ % 2 } 1..6; my @b = grep { $_->[0] } map { [$_ % 3, $_] } 1..4; print "@a|", join(",", map { $_->[1] } @b), "\n";
