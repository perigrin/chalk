my $s = $ENV{CHALK_NO_SUCH} // 'AAAA'; my $r = \$s; vec(my $t = $s, 0, 8) = 66; print "$s $t\n";
