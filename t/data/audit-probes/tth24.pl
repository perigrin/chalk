my $s = "a:b:c"; my ($x, $y) = split /:/, $s; my $n = () = split /:/, $s; my $l = (split /:/, $s)[-1]; my $c = scalar(my @t = split /:/, $s, -1); print "$x$y$n$l$c\n";
