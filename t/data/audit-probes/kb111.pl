my @a = (1, 2, 3); my $n = grep { $_ > 1 } @a; my $m = () = map { ($_, $_) } @a; print "$n $m\n";
