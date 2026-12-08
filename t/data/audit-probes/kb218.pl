my @a = ('2', '10', '1'); my ($mx) = sort { $b <=> $a } @a; my ($ms) = sort { $b cmp $a } @a; print "$mx $ms\n";
