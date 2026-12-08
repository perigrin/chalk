my $x = $ENV{CHALK_NO_SUCH} // 1; my $f = sprintf("%d-%s", $x, $x); $x++; print "$f $x\n";
