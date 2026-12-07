my $r = [3, 1, 2]; unshift @$r, 0; my $p = pop @$r; my $s = shift @$r; splice(@$r, 1, 0, 9); print "@$r $p $s ", $#$r, " ", $r->$#*, "\n";
