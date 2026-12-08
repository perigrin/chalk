my $c = $ENV{CHALK_NO_SUCH} // "3"; my $s = '-' x $c; my @l = (0) x $c; print "$s ", scalar(@l), "\n";
