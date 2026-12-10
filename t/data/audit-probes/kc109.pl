sub pair { return wantarray ? (7, 8) : 9 } my %h = (a => pair()); my $r = [pair()]; my $c = scalar(my @x = pair()); print "$h{a} $h{7} @$r $c\n";
