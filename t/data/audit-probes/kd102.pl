sub f { splice @_, 0, 1 } my @a = (1, 2, 3); my $x = f(@a); print "$x @a\n";
