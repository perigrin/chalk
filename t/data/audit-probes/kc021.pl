my $s = $ENV{CHALK_NO_SUCH} // 'AAAA'; my $r = \$s; my $t = $s; vec($t, 1, 8) = 67; print "$s $t\n";
