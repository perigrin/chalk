my $x = $ENV{CHALK_NO_SUCH} // 1; my $s = join ',', $x, ($x = 5), $x; print "$s\n";
