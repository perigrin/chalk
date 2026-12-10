my $x; my $rx = \$x; my $s = $ENV{CHALK_NO_SUCH} // 'ab'; my $rs = \$s; ($x = $s) .= 'z'; print "$x $$rx $s\n";
