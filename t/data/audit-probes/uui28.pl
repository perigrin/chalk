my $str = "k=v"; my ($k, $v) = split /=/, $str or print "no\n"; my $n = (my @p = split /,/, ""); print "[$n]$k$v\n"; print "empty\n" unless (my @z = split /,/, "");
