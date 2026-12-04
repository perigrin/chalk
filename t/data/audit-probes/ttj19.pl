my @w = qw(pear Apple fig banana); my @s = map { $_->[1] } sort { $a->[0] <=> $b->[0] or $a->[1] cmp $b->[1] } map { [length, $_] } @w; print "@s\n";
