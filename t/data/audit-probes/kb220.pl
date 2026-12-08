my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $o = ord($s); my $c = chr($o + 1); my $r = join '', map { chr(ord($_) ^ 32) } split //, $s; print "$o $c $r\n";
