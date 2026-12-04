my @x = (1, 2); my $s = join ",", scalar(@x), do { @x = (1, 2, 3); scalar @x }; print "$s\n";
