my $s = $ENV{CHALK_NO_SUCH} // "ab\n"; my $r = \$s; chop(my $t = $s); my $u; chomp($u = $s); print length($s), length($t), length($u), "\n";
