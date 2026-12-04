my $s = "k1=v1&k2=v2&k3"; my %h = map { my ($k, $v) = split /=/; ($k, $v // "") } split /&/, $s; print join(",", map { "$_:$h{$_}" } sort keys %h), "\n";
