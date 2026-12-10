my @a = ('a', 'b'); my $s = join '-', @a, (push(@a, 'c'), @a); print "$s\n";
