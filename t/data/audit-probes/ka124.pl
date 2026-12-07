my $s = $ENV{CHALK_NO_SUCH} // "a,b,,c,,"; my @a = split /,/, $s; my @b = split /,/, $s, -1; my @c = split /,/, $s, 2; print scalar(@a), scalar(@b), " $c[1]\n";
