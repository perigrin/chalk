my $c = $ENV{CHALK_NO_SUCH} // "a"; my $o = ord $c; print $o, " ", chr($o + 1), " ", ord(""), "\n";
