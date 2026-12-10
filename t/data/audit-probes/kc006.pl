our $Y = $ENV{CHALK_NO_SUCH} // 6; my ($a, $b) = (0, 0); ($a = $Y) -= 1; (my $c = $Y) *= 3; print "$a $c $Y\n";
