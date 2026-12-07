my $s = $ENV{CHALK_NO_SUCH} // "hello"; my @o = map { ord } split //, $s; print "@o\n"; print join("", map { chr($_ - 32) } @o), "\n";
