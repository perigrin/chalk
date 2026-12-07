my @log; my $l = sub { push @log, @_; scalar @log }; $l->("a"); my $n = $l->("b", "c"); print "$n @log\n";
