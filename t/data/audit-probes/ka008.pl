print "before\n"; my $c = $ENV{CHALK_NO_SUCH} // 3; exit $c if $c; print "after\n";
