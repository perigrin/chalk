my $y = $ENV{CHALK_NO_SUCH} // 1; my $inc = sub { $y++ }; $inc->(); my $x; ($x = $y) += 10; print "$x $y\n";
