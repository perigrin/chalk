my $v = $ENV{CHALK_NO_SUCH} // 3.14159; printf "%.2f|%5.1f|%-4d|%x|%o|%e|%s\n", $v, $v, 42, 255, 8, 1234.5, "s";
