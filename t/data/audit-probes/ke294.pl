my %h = (a => {n => 'x'}); for my $e (values %h) { $e->{n} .= 'y'; print "$h{a}{n} " } print "\n";
