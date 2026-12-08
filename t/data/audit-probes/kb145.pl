my $n = 0; my $f = $ENV{CHALK_NO_SUCH} // 0; my $r = ($f and $n++) || ($n += 10); print "$r $n\n";
