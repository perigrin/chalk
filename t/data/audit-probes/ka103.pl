my $x = $ENV{CHALK_NO_SUCH} // 4; my $y = sub { $x * 2 }->(); print "$y\n";
