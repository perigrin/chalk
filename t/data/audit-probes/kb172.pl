my $s = $ENV{CHALK_NO_SUCH} // 'ab'; my $r = \$s; my $t = $s; $t x= 2; $t++; print "$s $t\n";
