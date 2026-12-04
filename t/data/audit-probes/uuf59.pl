sub risky { die "bad $_[0]\n" if $_[0] > 1; "ok$_[0]" } my @o = map { eval { risky($_) } // "E" } 1..3; print "@o|$@";
