my $b = { cur => 'top' }; my @seen; sub walk { my ($n) = @_; local $b->{cur} = $n; push @seen, $b->{cur}; walk($n - 1) if $n > 0; push @seen, $b->{cur} } walk(2); print "@seen $b->{cur}\n";
