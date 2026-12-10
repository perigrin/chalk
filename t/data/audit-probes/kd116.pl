my @a = (1 .. 4); sub g { splice @a, 0, 2 } my $x = g(); print "$x @a\n";
