my $s = "k1=v1;k2=v2"; my $c = 0; $c += (my ($k, $v) = split /=/, $_) for split /;/, $s; print "$c\n";
