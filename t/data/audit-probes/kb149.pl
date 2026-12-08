my $z = $ENV{CHALK_NO_SUCH} // 0; my @a = (1, 2); my $r = $z || @a; print "$r\n";
