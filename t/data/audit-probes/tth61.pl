my $s = "a=1, b=2, c=3"; my @pairs = split /,\s*/, $s; my %h = map { split /=/ } @pairs; my $sum = 0; $sum += $_ for values %h; my $ks = join "", sort keys %h; print "$ks$sum ", scalar(@pairs), "\n";
