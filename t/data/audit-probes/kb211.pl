my $s = $ENV{CHALK_NO_SUCH} // 'foo'; my $n = -$s; my $m = -$n; print "$n $m\n";
