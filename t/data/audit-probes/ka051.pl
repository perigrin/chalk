my $a = []; my $h = {}; push @$a, 1; $h->{k} = 2; print scalar(@$a), scalar(%$h) ? 1 : 0, ref $a, ref $h, "\n";
