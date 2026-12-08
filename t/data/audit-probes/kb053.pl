sub dv { $_[0] / $_[1] } my $d = $ENV{CHALK_NO_SUCH} // 0; my $r = eval { dv(1, $d) }; print $@ ? "E\n" : "N\n"; print dv(9, 3), "\n";
