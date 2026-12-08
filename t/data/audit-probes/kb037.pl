my $s = $ENV{CHALK_NO_SUCH} // "hello"; substr($s, 1, 2) = "XY"; print "$s\n";
