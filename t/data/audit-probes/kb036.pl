my $s = $ENV{CHALK_NO_SUCH} // "hello"; substr($s, 0, 1, "J"); print "$s\n";
