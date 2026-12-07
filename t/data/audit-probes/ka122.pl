my $s = $ENV{CHALK_NO_SUCH} // "abcabc"; print index($s, "c"), rindex($s, "c"), index($s, "z"), index($s, "b", 2), "\n";
