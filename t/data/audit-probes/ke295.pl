my %h = (a => {n => 'x'}); for my $e (values %h) { $e->{n} =~ s/x/X/; print "$h{a}{n} " } print "\n";
