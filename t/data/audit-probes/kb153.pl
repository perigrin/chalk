my $s = $ENV{CHALK_NO_SUCH} // "line\n"; my $r = \$s; chomp(my $l = $s); print length($s), length($l), "\n";
