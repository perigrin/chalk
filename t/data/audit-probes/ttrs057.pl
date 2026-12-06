my @a = (1, 2, 3); my $r = [1, 2]; $_++ for $r->[$#$r]; $_++ for $r->[$#{$r}]; print "@$r\n";
