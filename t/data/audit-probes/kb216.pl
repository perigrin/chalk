my $v = $ENV{CHALK_NO_SUCH} // 255; printf "%x %o %b %e %05.1f %-3s|\n", $v, $v, $v, $v, 3.14159, 'a';
