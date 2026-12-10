my $x = $ENV{CHALK_NO_SUCH} // 1; my @l = ($x, $x++, $x); print "@l\n";
